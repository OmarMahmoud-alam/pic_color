package com.omar.pic_color.capture

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.nio.ByteBuffer

class RgbaPackerTest {
    private fun pixel(x: Int, y: Int) = byteArrayOf(x.toByte(), y.toByte(), (x + y).toByte(), 255.toByte())

    private fun plane(width: Int, height: Int, rowStride: Int): ByteBuffer {
        val bytes = ByteArray(rowStride * (height - 1) + width * 4) { 0x7F }
        for (y in 0 until height) for (x in 0 until width) {
            pixel(x, y).copyInto(bytes, y * rowStride + x * 4)
        }
        return ByteBuffer.wrap(bytes)
    }

    private fun expected(width: Int, height: Int): ByteArray {
        val out = ByteArray(width * height * 4)
        for (y in 0 until height) for (x in 0 until width) {
            pixel(x, y).copyInto(out, (y * width + x) * 4)
        }
        return out
    }

    @Test
    fun dropsRowPadding() {
        val packed = RgbaPacker.pack(plane(3, 4, rowStride = 16), 3, 4, rowStride = 16)
        assertArrayEquals(expected(3, 4), packed)
    }

    @Test
    fun copiesTightRowsAsIs() {
        val packed = RgbaPacker.pack(plane(5, 2, rowStride = 20), 5, 2, rowStride = 20)
        assertArrayEquals(expected(5, 2), packed)
    }

    @Test
    fun handlesSinglePixel() {
        val packed = RgbaPacker.pack(plane(1, 1, rowStride = 64), 1, 1, rowStride = 64)
        assertArrayEquals(expected(1, 1), packed)
    }

    @Test
    fun ignoresBufferPosition() {
        val buffer = plane(2, 3, rowStride = 12).apply { position(5) }
        assertArrayEquals(expected(2, 3), RgbaPacker.pack(buffer, 2, 3, rowStride = 12))
    }

    @Test
    fun rejectsNonRgbaPlanes() {
        assertThrows(IllegalArgumentException::class.java) {
            RgbaPacker.pack(plane(2, 2, 8), 2, 2, rowStride = 8, pixelStride = 3)
        }
    }
}
