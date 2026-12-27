// SPDX-FileCopyrightText: 2026 lauroro
// SPDX-License-Identifier: Zlib

package main

import "core:fmt"
import rl "vendor:raylib"

SCREEN_WIDTH :: 1280
SCREEN_HEIGHT :: 720
PLAYER_SPEED :: 200.0

Player :: struct {
	using position: rl.Vector2,
	direction:      rl.Vector2,
	size:           rl.Vector2,
}

main :: proc() {
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "TEST RAYLIB + ODIN")
	defer rl.CloseWindow()

	rl.SetTargetFPS(60)

	player := Player {
		position = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2},
		size     = {40, 40},
	}

	for !rl.WindowShouldClose() {
		dt := rl.GetFrameTime()

		player.direction = {0, 0}

		if rl.IsKeyDown(.W) || rl.IsKeyDown(.UP) {
			player.direction.y = -1
		}
		if rl.IsKeyDown(.S) || rl.IsKeyDown(.DOWN) {
			player.direction.y = 1
		}
		if rl.IsKeyDown(.A) || rl.IsKeyDown(.LEFT) {
			player.direction.x = -1
		}
		if rl.IsKeyDown(.D) || rl.IsKeyDown(.RIGHT) {
			player.direction.x = 1
		}

		player.direction = rl.Vector2Normalize(player.direction)

		player.x += player.direction.x * f32(PLAYER_SPEED) * dt
		player.y += player.direction.y * f32(PLAYER_SPEED) * dt

		rl.BeginDrawing()
		rl.ClearBackground(rl.DARKGREEN)
		rl.DrawRectangleV(player.position, player.size, rl.GREEN)
		rl.DrawFPS(10, 10)
		rl.EndDrawing()
	}
}
