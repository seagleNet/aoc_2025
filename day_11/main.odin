package main

import "core:fmt"
import "core:os"
import "core:strings"

INPUT_FILE :: "input.txt"

Devices :: map[string][]string

main :: proc() {
	data, err := os.read_entire_file(INPUT_FILE, context.allocator)
	if err != nil {
		fmt.printfln("failed to read file: %q: %v", INPUT_FILE, err)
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
		device, sep, rest := strings.partition(line, ":")
		if sep == "" {
			fmt.printfln("failed to partition line: %q", line)
			os.exit(1)
		}
		targets := strings.fields(rest)
		devices[device] = targets
	}
	return devices
}

delete_devices :: proc(devices: Devices) {
	for _, targets in devices {
		delete(targets)
	}
	delete(devices)
}

part_1 :: proc(devices: Devices) -> int {
	return count_paths_to_out(devices, device = "you")
}

count_paths_to_out :: proc(devices: Devices, device: string) -> int {
	if device == "out" {
		return 1
	}
	count := 0
	for target in devices[device] {
		count += count_paths_to_out(devices, target)
	}
	return count
}
