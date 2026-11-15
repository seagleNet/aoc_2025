package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_FILE :: "input.txt"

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
	fmt.println(part_1(points))
	fmt.println(part_2(points))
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

part_1 :: proc(points: [][2]int) -> int {
	largest := 0
	for i in 0 ..< len(points) {
		for j in i + 1 ..< len(points) {
			a := area(points[i], points[j])
			if a <= largest {
				continue
			}
			largest = a
		}
	}
	return largest
}

part_2 :: proc(points: [][2]int) -> int {
	largest := 0
	for i in 0 ..< len(points) {
		for j in i + 1 ..< len(points) {
			a := area(points[i], points[j])
			if a <= largest {
				continue
			}
			if rect_valid(points[i], points[j], points) {
				largest = a
			}
		}
	}
	return largest
}

area :: proc(p: [2]int, q: [2]int) -> int {
	a := abs(p.x - q.x) + 1
	b := abs(p.y - q.y) + 1
	return a * b
}

rect_valid :: proc(p: [2]int, q: [2]int, points: [][2]int) -> bool {
	a := [2]int{p.x, q.y}
	b := [2]int{q.x, p.y}

	return point_inside(a, points) && point_inside(b, points) && area_uncut(p, q, points)
}

point_inside :: proc(p: [2]int, points: [][2]int) -> bool {
	crossings := 0
	for i in 0 ..< len(points) {
		start := points[i]
		end := points[(i + 1) % len(points)]
		edge_y_lo := min(start.y, end.y)
		edge_y_hi := max(start.y, end.y)
		if p.x == start.x && (edge_y_lo <= p.y && p.y <= edge_y_hi) {
			return true
		}
		edge_x_lo := min(start.x, end.x)
		edge_x_hi := max(start.x, end.x)
		if p.y == start.y && (edge_x_lo <= p.x && p.x <= edge_x_hi) {
			return true
		}
		if start.x != end.x {
			continue
		}
		if p.x < start.x && (edge_y_lo <= p.y && p.y < edge_y_hi) {
			crossings += 1
		}
	}
	return crossings % 2 != 0
}

area_uncut :: proc(p: [2]int, q: [2]int, points: [][2]int) -> bool {
	rect_x_lo := min(p.x, q.x)
	rect_x_hi := max(p.x, q.x)
	rect_y_lo := min(p.y, q.y)
	rect_y_hi := max(p.y, q.y)

	for i in 0 ..< len(points) {
		start := points[i]
		end := points[(i + 1) % len(points)]
		if start.x != end.x {
			edge_x_lo := min(start.x, end.x)
			edge_x_hi := max(start.x, end.x)
			if start.y <= rect_y_lo || start.y >= rect_y_hi {
				continue
			}
			if edge_x_hi <= rect_x_lo || edge_x_lo >= rect_x_hi {
				continue
			}
			return false
		}
		edge_y_lo := min(start.y, end.y)
		edge_y_hi := max(start.y, end.y)
		if start.x <= rect_x_lo || start.x >= rect_x_hi {
			continue
		}
		if edge_y_hi <= rect_y_lo || edge_y_lo >= rect_y_hi {
			continue
		}
		return false
	}

	return true
}
