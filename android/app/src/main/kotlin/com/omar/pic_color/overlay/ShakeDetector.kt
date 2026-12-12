package com.omar.pic_color.overlay

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import kotlin.math.sqrt

/**
 * F32: two strong jolts within [WINDOW_MS] count as a shake, then nothing
 * for [COOLDOWN_MS] so one shake is one capture. Listens only while on.
 */
class ShakeDetector(context: Context, private val onShake: () -> Unit) : SensorEventListener {
    private val sensors = context.getSystemService(SensorManager::class.java)
    private val accelerometer = sensors?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private var listening = false
    private var firstJolt = 0L
    private var lastShake = 0L

    fun setEnabled(enabled: Boolean) {
        if (enabled == listening || accelerometer == null) return
        listening = enabled
        if (enabled) {
            sensors.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI)
        } else {
            sensors.unregisterListener(this)
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        val (x, y, z) = event.values
        val g = sqrt(x * x + y * y + z * z) / SensorManager.GRAVITY_EARTH
        if (g < THRESHOLD_G) return
        val now = System.currentTimeMillis()
        if (now - lastShake < COOLDOWN_MS) return
        if (now - firstJolt > WINDOW_MS) {
            firstJolt = now
            return
        }
        lastShake = now
        firstJolt = 0
        onShake()
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private companion object {
        const val THRESHOLD_G = 2.5f
        const val WINDOW_MS = 600L
        const val COOLDOWN_MS = 1500L
    }
}
