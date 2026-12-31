// SPDX-FileCopyrightText: 2026 lauroro
// SPDX-License-Identifier: Zlib

package box_tile_movement

import rl "vendor:raylib"

SCREEN_WIDTH :: 720
SCREEN_HEIGHT :: 720
TILE_SIZE :: 24
MOVEMENT_SPEED :: 120.0

Direction :: enum {
	UP,
	DOWN,
	LEFT,
	RIGHT,
	STATIONARY,
}

Entity :: struct {
	position:        rl.Vector2,
	target_position: rl.Vector2,
	moving:          bool,
	direction:       Direction,
	size:            rl.Vector2,
}

direction_to_vector :: proc(dir: Direction) -> rl.Vector2 {
	dir_vector: rl.Vector2
	switch dir {
	case .UP:
		dir_vector = rl.Vector2{0, -1}
	case .DOWN:
		dir_vector = rl.Vector2{0, 1}
	case .LEFT:
		dir_vector = rl.Vector2{-1, 0}
	case .RIGHT:
		dir_vector = rl.Vector2{1, 0}
	case .STATIONARY:
		dir_vector = rl.Vector2{0, 0}
	}
	return dir_vector
}

set_direction :: proc(e: ^Entity, dir: Direction) {
	if e.moving || dir == .STATIONARY {
		//it should complete ongoing movement
		return
	}

	e.direction = dir
	dir_vector := direction_to_vector(dir)

	e.target_position = e.position + dir_vector * TILE_SIZE
	e.moving = true
}

move_entity :: proc(e: ^Entity, dt: f32) {
	if !e.moving {
		return
	}

	step := MOVEMENT_SPEED * dt
	dir_vector := direction_to_vector(e.direction)

	if dir_vector.x != 0 {
		e.position.x += dir_vector.x * step

		if (dir_vector.x > 0 && e.position.x >= e.target_position.x) ||
		   (dir_vector.x < 0 && e.position.x <= e.target_position.x) {
			e.position.x = e.target_position.x
			e.moving = false
		}
	} else {
		e.position.y += dir_vector.y * step

		if (dir_vector.y > 0 && e.position.y >= e.target_position.y) ||
		   (dir_vector.y < 0 && e.position.y <= e.target_position.y) {
			e.position.y = e.target_position.y
			e.moving = false
		}
	}
}

draw_grid :: proc() {
	grid_color := rl.Color{40, 90, 50, 255}

	for x: i32 = 0; x <= SCREEN_WIDTH; x += TILE_SIZE {
		rl.DrawLine(x, 0, x, SCREEN_HEIGHT, grid_color)
	}

	for y: i32 = 0; y <= SCREEN_HEIGHT; y += TILE_SIZE {
		rl.DrawLine(0, y, SCREEN_WIDTH, y, grid_color)
	}
}

Run :: proc() {
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "TEST RAYLIB + ODIN")
	defer rl.CloseWindow()

	rl.SetTargetFPS(60)

	player := Entity {
		position        = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2},
		size            = {TILE_SIZE, TILE_SIZE},
		direction       = .STATIONARY,
		moving          = false,
		target_position = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2},
	}

	for !rl.WindowShouldClose() {
		dt := rl.GetFrameTime()

		if rl.IsKeyDown(.W) || rl.IsKeyDown(.UP) {
			set_direction(&player, .UP)
		}
		if rl.IsKeyDown(.S) || rl.IsKeyDown(.DOWN) {
			set_direction(&player, .DOWN)
		}
		if rl.IsKeyDown(.A) || rl.IsKeyDown(.LEFT) {
			set_direction(&player, .LEFT)
		}
		if rl.IsKeyDown(.D) || rl.IsKeyDown(.RIGHT) {
			set_direction(&player, .RIGHT)
		}

		move_entity(&player, dt)

		rl.BeginDrawing()
		rl.ClearBackground(rl.DARKGREEN)

		draw_grid()

		rl.DrawRectangleV(player.position, player.size, rl.GREEN)
		rl.DrawFPS(10, 10)
		rl.EndDrawing()
	}
}
