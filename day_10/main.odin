package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_FILE :: "input.txt"

Machine :: struct {
	diagram: Bits,
	buttons: []Bits,
	joltage: []int,
}

Bits :: bit_set[0 ..< 16;u16]

main :: proc() {
	data, err := os.read_entire_file(INPUT_FILE, context.allocator)
	if err != nil {
		fmt.printfln("failed to read file: %v: %v", INPUT_FILE, err)
		os.exit(1)
	}
	defer delete(data, context.allocator)

	lines := read_lines(data)
	defer delete(lines)

	machines := create_machines(lines)
	defer delete_machines(machines)

	fmt.println(part_1(machines))
}

read_lines :: proc(data: []byte) -> []string {
	str := string(data)
	lines: [dynamic]string
	split := strings.split_lines(str)
	defer delete(split)
	for s in split {
		trimmed := strings.trim_space(s)
		if len(trimmed) > 0 {
			append(&lines, trimmed)
		}
	}
	return lines[:]
}

create_machines :: proc(lines: []string) -> []Machine {
	machines: [dynamic]Machine
	for s in lines {
		append(&machines, parse_machine(s))
	}
	return machines[:]
}

delete_machines :: proc(machines: []Machine) {
	for machine in machines {
		delete(machine.buttons)
		delete(machine.joltage)
	}
	delete(machines)
}

parse_machine :: proc(raw: string) -> Machine {
	diagram: Bits
	buttons: [dynamic]Bits
	joltage: []int

	fields := strings.fields(raw)
	defer delete(fields)
	for f in fields {
		switch {
		case strings.starts_with(f, "["):
			trim := strings.trim(f, "[]")
			diagram = parse_diagram(trim)
		case strings.starts_with(f, "("):
			trim := strings.trim(f, "()")
			append(&buttons, parse_buttons(trim))
		case strings.starts_with(f, "{"):
			trim := strings.trim(f, "{}")
			joltage = parse_numbers(trim)
		}
	}

	return {diagram, buttons[:], joltage}
}

parse_diagram :: proc(str: string) -> Bits {
	bits: Bits
	for s, i in str {
		switch s {
		case '.':
			continue
		case '#':
			bits += {i}
		case:
			fmt.printfln("unknown diagram light state: %v", s)
			os.exit(1)
		}
	}
	return bits
}

parse_buttons :: proc(str: string) -> Bits {
	input := str
	bits: Bits
	for s in strings.split_iterator(&input, ",") {
		i, ok := strconv.parse_int(s)
		if !ok {
			fmt.printfln("failed to parse number from: %v", s)
			os.exit(1)
		}
		bits += {i}
	}
	return bits
}

parse_numbers :: proc(str: string) -> []int {
	input := str
	numbers: [dynamic]int
	for s in strings.split_iterator(&input, ",") {
		i, ok := strconv.parse_int(s)
		if !ok {
			fmt.printfln("failed to parse number from: %v", s)
			os.exit(1)
		}
		append(&numbers, i)
	}
	return numbers[:]
}

part_1 :: proc(machines: []Machine) -> int {
	result := 0
	for m in machines {
		result += fewest_presses_diagram(m)
	}
	return result
}

fewest_presses_diagram :: proc(machine: Machine) -> int {
	fewest := max(int)
	for mask in 0 ..< 1 << uint(len(machine.buttons)) {
		state: Bits
		count := 0
		for i in 0 ..< len(machine.buttons) {
			if mask & (1 << uint(i)) != 0 {
				state = state ~ machine.buttons[i]
				count += 1
			}
		}
		if count >= fewest {
			continue
		}
		if state == machine.diagram {
			fewest = count
		}
	}
	return fewest
}
