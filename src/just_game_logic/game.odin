// SPDX-FileCopyrightText: 2026 lauroro
// SPDX-License-Identifier: Zlib

package just_game_logic

// This doesn't use raylib, it's just some coding I did when experimenting with odin
// to get used to it, and just spend a couple hours enjoying it

import "core:bufio"
import "core:fmt"
import "core:math/rand"
import "core:os"
import "core:strconv"


HealingPotion :: struct {
	amount: int,
	qty:    int,
}

Inventory :: struct {
	healing_potions: [dynamic]HealingPotion,
}

Entity :: struct {
	name: string,
	hp:   int,
	atk:  int,
}

Player :: struct {
	using entity: Entity,
	inventory:    Inventory,
	exp:          int,
	lvl:          int,
}

Enemy :: struct {
	using entity: Entity,
	exp_value:    int,
}

GameStatus :: enum {
	RUNNING,
	VICTORY,
	GAME_OVER,
}

Game :: struct {
	player:  Player,
	enemies: [dynamic]Enemy,
	turn:    int,
	status:  GameStatus,
}

new_enemy :: proc(name: string) -> Enemy {
	return Enemy {
		entity = Entity{name = name, hp = rand.int_max(20) + 10, atk = rand.int_max(6) + 1},
		exp_value = rand.int_max(5) + 3,
	}
}

game_info :: proc(g: Game) {
	fmt.printfln(
		"\n\n--- Game Info ---\nTurn: %d\nPlayer \"%s\": hp: %d, atk: %d, inventory: %v\nEnemies:",
		g.turn,
		g.player.name,
		g.player.hp,
		g.player.atk,
		g.player.inventory,
	)

	if len(g.enemies) == 0 {
		fmt.println("  Nessun nemico")
		return
	}

	for enemy in g.enemies {
		fmt.printfln("  %s - hp: %d, atk: %d", enemy.name, enemy.hp, enemy.atk)
	}
}


attack_enemy :: proc(g: ^Game, idx: int) -> bool {
	if idx < 0 || idx >= len(g.enemies) {
		return false
	}

	g.enemies[idx].hp = max(0, g.enemies[idx].hp - g.player.atk)

	if g.enemies[idx].hp == 0 {
		ordered_remove(&g.enemies, idx)
		loot_enemy(g)
	}

	return true
}


use_healing_potion :: proc(g: ^Game, idx: int) -> bool {
	potions := &g.player.inventory.healing_potions

	if idx < 0 || idx >= len(potions^) {
		return false
	}

	if potions[idx].qty <= 0 {
		return false
	}

	g.player.hp += potions[idx].amount
	potions[idx].qty -= 1

	if potions[idx].qty == 0 {
		ordered_remove(potions, idx)
	}

	return true
}


add_healing_potion :: proc(g: ^Game) {
	potion := HealingPotion {
		amount = rand.int_max(7) + 3,
		qty    = 1,
	}

	for i in 0 ..< len(g.player.inventory.healing_potions) {
		if g.player.inventory.healing_potions[i].amount == potion.amount {
			g.player.inventory.healing_potions[i].qty += 1
			return
		}
	}

	append(&g.player.inventory.healing_potions, potion)
}


damage_player :: proc(g: ^Game) {
	total := 0
	for e in g.enemies {
		total += e.atk
	}
	g.player.hp = max(0, g.player.hp - total)
}

loot_enemy :: proc(g: ^Game) {
	if rand.int_max(100) + 1 > 65 {
		add_healing_potion(g)
		fmt.println("The enemy dropped an HEALING_POTION... added to your inventory")
	}
}

Run :: proc() {
	fmt.println("Game Start!")
	game := Game {
		enemies = make([dynamic]Enemy),
		player = Player {
			entity = Entity{name = "Poldo", hp = 30, atk = 5},
			exp = 0,
			lvl = 1,
			inventory = Inventory{healing_potions = make([dynamic]HealingPotion)},
		},
		status = .RUNNING,
	}
	defer delete(game.enemies)
	defer delete(game.player.inventory.healing_potions)

	append(&game.enemies, new_enemy("Gigi"))
	append(&game.enemies, new_enemy("Pippo"))
	append(&game.enemies, new_enemy("Chicco"))

	add_healing_potion(&game)

	scanner: bufio.Scanner
	bufio.scanner_init(&scanner, os.to_reader(os.stdin))
	defer bufio.scanner_destroy(&scanner)

	input: string

	for game.status == .RUNNING {
		game_info(game)

		fmt.println("\nPick action:\n  1. Attack\n  2. Use Potion")
		if bufio.scanner_scan(&scanner) {
			input = bufio.scanner_text(&scanner)
		}
		if err := bufio.scanner_error(&scanner); err != nil {
			fmt.eprintln("Error occurred while reading user input: %v", err)
		}

		switch input {
		case "1":
			fmt.println("Type the index of the enemy you want to attack")
			if bufio.scanner_scan(&scanner) {
				input = bufio.scanner_text(&scanner)
			}
			if err := bufio.scanner_error(&scanner); err != nil {
				fmt.eprintln("Error occurred while reading user input: %v", err)
			}
			if idx, ok := strconv.parse_int(input); ok {
				attack_enemy(&game, idx)
			} else {
				fmt.eprintln("Error strconv")
				return
			}
		case "2":
			fmt.println("Type the index of the potion you want to use")
			if bufio.scanner_scan(&scanner) {
				input = bufio.scanner_text(&scanner)
			}
			if err := bufio.scanner_error(&scanner); err != nil {
				fmt.eprintln("Error occurred while reading user input: %v", err)
			}
			if idx, ok := strconv.parse_int(input); ok {
				use_healing_potion(&game, idx)
			} else {
				fmt.eprintln("Error strconv")
				return
			}
		case:
			continue
		}

		if len(game.enemies) > 0 {
			damage_player(&game)
		}

		if game.player.hp == 0 {
			game.status = .GAME_OVER
		}

		if len(game.enemies) == 0 {
			game.status = .VICTORY
		}

		game.turn += 1
	}

	#partial switch game.status {
	case .VICTORY:
		fmt.println("YOU WON!")
	case .GAME_OVER:
		fmt.println("YOU LOST...")
	}
}
