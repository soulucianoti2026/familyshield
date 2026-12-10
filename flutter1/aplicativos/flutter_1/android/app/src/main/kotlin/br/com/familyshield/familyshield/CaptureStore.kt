package br.com.familyshield.familyshield

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper

/** Durable bounded inbox; acknowledgement only follows a successful Flutter save. */
class CaptureStore(context: Context) : SQLiteOpenHelper(context, "notification_inbox.db", null, 1) {
    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE inbox (id TEXT PRIMARY KEY, message TEXT NOT NULL, source TEXT NOT NULL, time INTEGER NOT NULL)")
        db.execSQL("CREATE TABLE seen (id TEXT PRIMARY KEY, received INTEGER NOT NULL)")
    }
    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) = Unit

    fun append(id: String, message: String, source: String, time: Long): Boolean {
        val db = writableDatabase
        db.beginTransaction()
        try {
            val seen = ContentValues().apply { put("id", id); put("received", System.currentTimeMillis()) }
            if (db.insertWithOnConflict("seen", null, seen, SQLiteDatabase.CONFLICT_IGNORE) == -1L) {
                db.setTransactionSuccessful(); return false
            }
            db.insertOrThrow("inbox", null, ContentValues().apply {
                put("id", id); put("message", message); put("source", source); put("time", time)
            })
            db.execSQL("DELETE FROM inbox WHERE id NOT IN (SELECT id FROM inbox ORDER BY time DESC, rowid DESC LIMIT 200)")
            db.execSQL("DELETE FROM seen WHERE id NOT IN (SELECT id FROM seen ORDER BY received DESC, rowid DESC LIMIT 2000)")
            db.setTransactionSuccessful()
            return true
        } finally { db.endTransaction() }
    }

    fun pending(): List<Map<String, Any>> {
        val result = mutableListOf<Map<String, Any>>()
        readableDatabase.rawQuery("SELECT id,message,source,time FROM inbox ORDER BY time DESC LIMIT 200", null).use { cursor ->
            while (cursor.moveToNext()) result.add(mapOf("id" to cursor.getString(0), "message" to cursor.getString(1), "source" to cursor.getString(2), "time" to cursor.getLong(3)))
        }
        return result
    }

    fun acknowledge(ids: List<String>) {
        val db = writableDatabase
        db.beginTransaction()
        try {
            ids.take(200).forEach { db.delete("inbox", "id = ?", arrayOf(it)) }
            db.setTransactionSuccessful()
        } finally { db.endTransaction() }
    }
}
