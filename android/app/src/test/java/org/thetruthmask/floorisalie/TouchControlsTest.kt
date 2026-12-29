package org.thetruthmask.floorisalie

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** The on-screen keys: which are shown when, and what touching them sends. */
class TouchControlsTest {
    private val events = EventQueue()
    private val controls = TouchControls(events)
    private val quit = controls.buttons.single { it.label == TouchControls.QUIT_LABEL }

    private fun touch(button: TouchControls.Button, gameState: String): Boolean =
        controls.onPointerDown(0, button.rect.x + 1, button.rect.y + 1, gameState)

    @Test fun quitIsTheOnlyButtonOnTheMainMenu() {
        assertEquals(listOf(quit), controls.shownIn("menu"))
    }

    @Test fun everyButtonIsShownWhilePlaying() {
        assertEquals(controls.buttons, controls.shownIn("playing"))
        assertEquals(controls.buttons, controls.shownIn("dying"))
    }

    @Test fun noButtonIsShownOnTheOtherScreens() {
        for (state in listOf("game_over", "level_clear", "level_editor")) {
            assertTrue(state, controls.shownIn(state).isEmpty())
            assertFalse(state, touch(quit, state))
        }
        assertTrue(events.get().isEmpty())
    }

    @Test fun touchingQuitSendsTheQuitEventAndNothingOnRelease() {
        for (state in listOf("menu", "playing")) {
            assertTrue(state, touch(quit, state))
            controls.onPointerUp(0)
            assertEquals(state, listOf<GameEvent>(GameEvent.Quit), events.get())
        }
    }

    @Test fun aKeyButtonSendsItsKeyDownThenUp() {
        val mask = controls.buttons.single { it.key == Keys.M }
        assertFalse("not on the menu", touch(mask, "menu"))
        assertTrue(touch(mask, "playing"))
        controls.onPointerUp(0)
        assertEquals(listOf(GameEvent.KeyDown(Keys.M), GameEvent.KeyUp(Keys.M)), events.get())
    }

    @Test fun noTwoButtonsOverlap() {
        for (a in controls.buttons) for (b in controls.buttons) {
            if (a === b) continue
            val apart = a.rect.right <= b.rect.x || b.rect.right <= a.rect.x || a.rect.bottom <= b.rect.y || b.rect.bottom <= a.rect.y
            assertTrue("${a.label} and ${b.label}", apart)
        }
    }
}
