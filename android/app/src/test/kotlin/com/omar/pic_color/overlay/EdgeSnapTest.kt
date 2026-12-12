package com.omar.pic_color.overlay

import org.junit.Assert.assertEquals
import org.junit.Test

class EdgeSnapTest {
    private val snap = EdgeSnap(
        screenWidth = 1080,
        screenHeight = 2400,
        bubbleSize = 168,
        safe = SafeArea(left = 0, top = 120, right = 0, bottom = 96),
    )

    @Test
    fun snapsToNearestSide() {
        assertEquals(BubbleOffset(0, 800), snap.snap(BubbleOffset(300, 800)))
        assertEquals(BubbleOffset(912, 800), snap.snap(BubbleOffset(600, 800)))
    }

    @Test
    fun keepsBubbleInsideSafeArea() {
        assertEquals(BubbleOffset(0, 120), snap.snap(BubbleOffset(10, -50)))
        assertEquals(BubbleOffset(912, 2136), snap.snap(BubbleOffset(1000, 3000)))
    }

    @Test
    fun avoidsSideCutouts() {
        val withCutout = EdgeSnap(2400, 1080, 168, SafeArea(left = 90, top = 0, right = 0, bottom = 0))
        assertEquals(90, withCutout.snap(BubbleOffset(5, 100)).x)
    }

    @Test
    fun fractionRoundTrips() {
        val offset = BubbleOffset(912, 1128)
        val fraction = snap.toFraction(offset)
        assertEquals(1.0, fraction.x, 1e-9)
        assertEquals(0.5, fraction.y, 1e-9)
        assertEquals(offset, snap.fromFraction(fraction))
    }

    @Test
    fun clampsFractionsOutOfRange() {
        assertEquals(BubbleOffset(0, 120), snap.fromFraction(BubbleFraction(-1.0, -0.5)))
        assertEquals(BubbleOffset(912, 2136), snap.fromFraction(BubbleFraction(4.0, 9.0)))
    }

    @Test
    fun avoidsRightCutoutAndBars() {
        val landscape = EdgeSnap(2400, 1080, 168, SafeArea(left = 0, top = 60, right = 130, bottom = 0))
        assertEquals(2400 - 130 - 168, landscape.snap(BubbleOffset(2300, 100)).x)
    }

    @Test
    fun dismissZoneSitsBottomCenterAboveNavBar() {
        val zone = DismissZone(1080, 2400, safeBottom = 96, targetSize = 168, margin = 100)
        assertEquals(456, zone.left)
        assertEquals(2400 - 96 - 100 - 168, zone.top)
    }

    @Test
    fun dismissZoneHitTest() {
        val zone = DismissZone(1080, 2400, safeBottom = 96, targetSize = 168, margin = 100)
        // Bubble centered on the target.
        assertEquals(true, zone.contains(BubbleOffset(zone.left, zone.top), 168))
        // Just inside and just outside one target size away.
        assertEquals(true, zone.contains(BubbleOffset(zone.left + 160, zone.top), 168))
        assertEquals(false, zone.contains(BubbleOffset(zone.left + 200, zone.top), 168))
        // Parked on the side, far away.
        assertEquals(false, zone.contains(BubbleOffset(912, 800), 168))
    }
}
