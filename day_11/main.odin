package main

import "core:fmt"
import "core:os"
import "core:strings"

INPUT_FILE :: "example.txt"

Devices :: map[string][]string

main :: proc() {
	data, err := os.read_entire_file(INPUT_FILE, context.allocator)
	if err != nil {
		fmt.printfln("failed to read file: %v: %v", INPUT_FILE, err)
		os.exit(1)
	}
	defer delete(data, context.allocator)

	lines := read_lines(data)
	defer delete(lines)

	devices := create_devices(lines)
	defer delete_devices(devices)

	fmt.println(part_1(devices))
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

create_devices :: proc(lines: []string) -> Devices {
	devices: Devices
	for line in lines {
		id, sep, rest := strings.partition(line, ":")
		if sep == "" {
			fmt.printfln("failed to partition line: %v", line)
		}
		labels := strings.fields(rest)
		devices[id] = labels
	}
	return devices
}

delete_devices :: proc(devices: Devices) {
	for _, value in devices {
		delete(value)
	}
	delete(devices)
}

part_1 :: proc(devices: Devices) -> int {
	return count_connections(devices, label = "you")
}

count_connections :: proc(devices: Devices, label: string) -> int {
	if label == "out" {
		return 1
	}
	count := 0
	for connect_to in devices[label] {
		count += count_connections(devices, connect_to)
	}
	return count
}
