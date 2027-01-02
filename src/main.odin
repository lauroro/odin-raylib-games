// SPDX-FileCopyrightText: 2026 lauroro
// SPDX-License-Identifier: Zlib

package main

import "core:fmt"
import "core:os"

import bdm "box_diag_movement"
import btm "box_tile_movement"
import jgl "just_game_logic"

main :: proc() {
	if len(os.args) < 2 {
		fmt.println("Missing args")
		return
	}

	switch os.args[1] {
	case "1":
		bdm.Run()
	case "2":
		jgl.Run()
	case "3":
		btm.Run()
	case:
		fmt.println("invalid input arg")
	}
}
