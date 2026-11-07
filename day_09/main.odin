package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_FILE :: "example.txt"

main :: proc() {
	data, err := os.read_entire_file(INPUT_FILE, context.allocator)
	if err != nil {
		fmt.printfln("failed to read file: %v: %v", INPUT_FILE, err)
		os.exit(1)
	}
	defer delete(data, context.allocator)

	lines := read_lines(data)
	defer delete(lines)
	points := parse_points(lines)
	defer delete(points)
	part_1 := largest_area(points, check_inside = false)
	fmt.println(part_1)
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

parse_points :: proc(lines: []string) -> [][2]int {
	points := make([][2]int, len(lines))
	for line, i in lines {
		line := line
		j := 0
		for s in strings.split_iterator(&line, ",") {
			if j >= 2 {
				fmt.printfln("failed to parse coordinates from: %q", lines[i])
				os.exit(1)
			}
			num, ok := strconv.parse_int(s)
			if !ok {
				fmt.printfln("failed to parse int from: %q", s)
				os.exit(1)
			}
			points[i][j] = num
			j += 1
		}
		if j != 2 {
			fmt.printfln("failed to parse coordinates from: %q", lines[i])
			os.exit(1)
		}
	}
	return points
}

largest_area :: proc(points: [][2]int, check_inside: bool) -> int {
	largest := 0
	for i in 0 ..< len(points) {
		for j in i + 1 ..< len(points) {
			if check_inside {

			}
			a := area(points[i], points[j])
			largest = max(largest, a)
		}
	}
	return largest
}

area :: proc(p: [2]int, q: [2]int) -> int {
	a := abs(p.x - q.x) + 1
	b := abs(p.y - q.y) + 1
	return a * b
}

is_inside :: proc(p: [2]int, q: [2]int, points: [][2]int) -> bool {
	result := true
	count := len(points)
	pq := [2]int{p.y, q.x}
	qp := [2]int{q.y, p.x}

	for i in 0 ..< count {

	}

	return result
}
