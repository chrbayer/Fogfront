package io.github.chrbayer.fogfront

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Tells the player what is new in their online games while the app is closed: that it is their
 * turn, that somebody has joined or that a game has started.
 *
 * Everything happens here and not in Dart, so no engine has to start for it.
 */
object Alerts {
    private const val TAG = "FogfrontAlerts"
    private const val CHANNEL = "turns"
    private const val CHANNEL_LOBBY = "lobby"

    /** The two notifications a game can have at the same time. */
    private const val TURN = 1
    private const val LOBBY = 2
    private const val JOB_REGULAR = 1
    private const val JOB_RETRY = 2
    private const val INTERVAL = 15 * 60 * 1000L

    /** Whether the player is looking at the app and needs no notification. */
    @Volatile
    var visible = false

    /** Called on the main thread when [state] has changed on its own. */
    var onChange: (() -> Unit)? = null

    private val worker = Executors.newSingleThreadExecutor()

    private fun prefs(context: Context) = context.getSharedPreferences("alerts", Context.MODE_PRIVATE)

    private fun map(context: Context, key: String) = JSONObject(prefs(context).getString(key, null) ?: "{}")

    private fun change(context: Context, key: String, action: (JSONObject) -> Unit) = synchronized(this) {
        val map = map(context, key).also(action)
        prefs(context).edit().putString(key, map.toString()).apply()
    }

    // ---------------------------------------------------------------- Settings

    fun isEnabled(context: Context) = prefs(context).getBoolean("enabled", false)

    /** Whether the player has been asked before. */
    fun isDecided(context: Context) = prefs(context).contains("enabled")

    fun setEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean("enabled", enabled).apply()
        val jobs = context.getSystemService(JobScheduler::class.java)
        if (enabled) {
            schedule(context)
        } else {
            jobs.cancel(JOB_REGULAR)
            jobs.cancel(JOB_RETRY)
            notifications(context).cancelAll()
        }
    }

    /** The games of this device as a list of server and ticket. */
    fun setGames(context: Context, games: List<Map<String, String>>, version: Int) {
        val list = JSONArray(games.map { JSONObject(it) }).toString()
        prefs(context).edit().putString("games", list).putInt("version", version).apply()
        val tickets = games.map { it["ticket"] }.toSet()
        for (key in listOf("told", "sent", "lobby")) {
            change(context, key) { map ->
                for (gone in map.keys().asSequence().toList() - tickets) {
                    map.remove(gone!!)
                    notifications(context).cancel(gone, TURN)
                    notifications(context).cancel(gone, LOBBY)
                }
            }
        }
    }

    /** The player has seen that turn [turn] is theirs. */
    fun seen(context: Context, ticket: String, turn: Int) {
        change(context, "told") { it.put(ticket, turn) }
        notifications(context).cancel(ticket, TURN)
    }

    fun setAddress(context: Context, address: String?) {
        prefs(context).edit().putString("address", address).apply()
        check(context)
        Handler(Looper.getMainLooper()).post { onChange?.invoke() }
    }

    // ------------------------------------------------------------------ Asking

    fun schedule(context: Context) {
        val jobs = context.getSystemService(JobScheduler::class.java)
        if (jobs.allPendingJobs.any { it.id == JOB_REGULAR }) return
        jobs.schedule(
            JobInfo.Builder(JOB_REGULAR, ComponentName(context, AlertJob::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(INTERVAL)
                .setPersisted(true)
                .build(),
        )
    }

    /** Asks all servers in the background. [done] is called in any case. */
    fun check(context: Context, retry: Boolean = false, done: () -> Unit = {}) {
        val app = context.applicationContext
        val lock = app.getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "fogfront:alerts")
        lock.acquire(60 * 1000L)
        worker.execute {
            try {
                if (!ask(app) && retry) retryLater(app)
            } catch (e: Exception) {
                Log.w(TAG, "Check failed", e)
            } finally {
                if (lock.isHeld) lock.release()
                done()
            }
        }
    }

    private fun retryLater(context: Context) {
        context.getSystemService(JobScheduler::class.java).schedule(
            JobInfo.Builder(JOB_RETRY, ComponentName(context, AlertJob::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .build(),
        )
    }

    /** False if a server could not be reached. */
    private fun ask(context: Context): Boolean {
        val games = JSONArray(prefs(context).getString("games", null) ?: "[]")
        val servers = (0 until games.length()).map { games.getJSONObject(it) }
            .groupBy({ it.getString("server") }, { it.getString("ticket") })
        var complete = true
        for ((server, tickets) in servers) {
            try {
                register(context, server, tickets)
                if (!isEnabled(context)) continue
                val infos = post(context, server, "status", JSONObject().put("tickets", JSONArray(tickets)))
                    ?.getJSONArray("games") ?: continue
                for ((i, ticket) in tickets.withIndex()) {
                    infos.optJSONObject(i)?.let { look(context, server, ticket, it) }
                }
            } catch (e: IOException) {
                complete = false
            }
        }
        return complete
    }

    /** Tells a server where to wake this app. Older servers do not know that. */
    private fun register(context: Context, server: String, tickets: List<String>) {
        val address = if (isEnabled(context)) prefs(context).getString("address", null) else null
        val sent = map(context, "sent")
        val open = tickets.filter { sent.optString(it) != (address ?: "") }
        if (open.isEmpty()) return
        val body = JSONObject().put("tickets", JSONArray(open)).put("address", address ?: JSONObject.NULL)
        if (post(context, server, "notify", body) == null) return
        change(context, "sent") { for (t in open) it.put(t, address ?: "") }
    }

    private fun look(context: Context, server: String, ticket: String, info: JSONObject) {
        val seat = info.getInt("seat")
        val seats = info.getJSONArray("seats")
        val mine = info.getString("status") == "running" &&
            info.getInt("current") == seat &&
            !seats.getJSONObject(seat).optBoolean("away")
        val turn = info.getInt("turn")
        lookAtLobby(context, server, ticket, info, mine)
        if (!mine) return notifications(context).cancel(ticket, TURN)
        if (visible || map(context, "told").optInt(ticket) == turn) return
        val names = (0 until seats.length()).map { seats.getJSONObject(it).getString("name") }
        show(
            context,
            server,
            ticket,
            TURN,
            context.getString(R.string.alert_title),
            context.getString(R.string.alert_text, names.joinToString(", "), turn),
        )
        change(context, "told") { it.put(ticket, turn) }
    }

    /**
     * Remembers how many people were waiting for a game, so that the next one who joins and the
     * start are noticed.
     */
    private fun lookAtLobby(context: Context, server: String, ticket: String, info: JSONObject, mine: Boolean) {
        val list = info.getJSONArray("seats")
        val seats = (0 until list.length()).map { list.getJSONObject(it) }
        val people = seats.filter { it.getString("kind") == "human" }.map { it.getString("name") }
        val before = map(context, "lobby")
        val title: String
        val text: String
        if (info.getString("status") == "lobby") {
            // Whoever created the game is there from the beginning.
            val isCreator = info.getInt("seat") == 0
            val known = if (before.has(ticket)) before.getInt(ticket) else 1
            change(context, "lobby") { it.put(ticket, people.size) }
            if (visible) return notifications(context).cancel(ticket, LOBBY)
            if (!isCreator || people.size <= known) return
            val free = seats.count { it.getString("kind") in listOf("open", "forAll") }
            title = context.getString(R.string.joined_title)
            text = context.resources.getQuantityString(
                R.plurals.joined_text,
                free,
                people.drop(1).joinToString(", "),
                free,
            )
        } else {
            if (!before.has(ticket)) return
            change(context, "lobby") { it.remove(ticket) }
            notifications(context).cancel(ticket, LOBBY)
            // Then that says enough.
            if (visible || mine || info.getString("status") != "running") return
            title = context.getString(R.string.started_title)
            text = seats.joinToString(", ") { it.getString("name") }
        }
        show(context, server, ticket, LOBBY, title, text)
    }

    /** Null if the server refuses. */
    private fun post(context: Context, server: String, action: String, body: JSONObject): JSONObject? {
        val connection = URL(server + "api/" + action).openConnection() as HttpURLConnection
        try {
            connection.connectTimeout = 10_000
            connection.readTimeout = 10_000
            connection.doOutput = true
            connection.setRequestProperty("content-type", "application/json")
            body.put("version", prefs(context).getInt("version", 0))
            connection.outputStream.use { it.write(body.toString().toByteArray()) }
            if (connection.responseCode != 200) return null
            return JSONObject(connection.inputStream.use { it.readBytes().decodeToString() })
        } catch (e: org.json.JSONException) {
            // Something else answers at this address.
            return null
        } finally {
            connection.disconnect()
        }
    }

    // ----------------------------------------------------------- Notifications

    private fun notifications(context: Context) = context.getSystemService(NotificationManager::class.java)

    private fun show(context: Context, server: String, ticket: String, id: Int, title: String, text: String) {
        val channel = if (id == TURN) CHANNEL else CHANNEL_LOBBY
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            notifications(context).createNotificationChannel(
                NotificationChannel(
                    channel,
                    context.getString(if (id == TURN) R.string.alert_channel else R.string.lobby_channel),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            )
            android.app.Notification.Builder(context, channel)
        } else {
            @Suppress("DEPRECATION")
            android.app.Notification.Builder(context)
        }
        // The app understands this address as "open that game".
        val game = Uri.Builder().scheme("fogfront").authority("open")
            .appendPath("ticket").appendPath(ticket)
            .appendQueryParameter("server", server).build()
        val intent = Intent(Intent.ACTION_VIEW, game, context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        notifications(context).notify(
            ticket,
            id,
            builder
                .setSmallIcon(R.drawable.ic_turn)
                .setContentTitle(title)
                .setContentText(text)
                .setAutoCancel(true)
                .setContentIntent(
                    PendingIntent.getActivity(
                        context,
                        0,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
                .build(),
        )
    }
}
