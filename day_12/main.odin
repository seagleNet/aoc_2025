package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_FILE :: "example.txt"
SHAPE_SIZE :: 3

Shape :: [SHAPE_SIZE]ShapeBits
ShapeBits :: bit_set[0 ..< SHAPE_SIZE;u8]
Region :: struct {
	size:    [2]int,
	targets: []int,
}
GridBits :: bit_set[0 ..< 50;u64]

main :: proc() {
	data, err := os.read_entire_file(INPUT_FILE, context.allocator)
	if err != nil {
		fmt.printfln("failed to read file: %q: %v", INPUT_FILE, err)
		os.exit(1)
	}
	defer delete(data, context.allocator)

	lines := read_lines(data)
	defer delete(lines)

	shapes := create_shapes(lines)
	defer delete(shapes)

	regions := create_regions(lines)
	defer delete_regions(regions)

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

create_shapes :: proc(lines: []string) -> []Shape {
	shapes: [dynamic]Shape
	shape_row_index := 0
	shape_rows: [SHAPE_SIZE]ShapeBits
	for line in lines {
		if strings.contains(line, "x") {
			break
		}
		if strings.ends_with(line, ":") {
			trim := strings.trim_suffix(line, ":")
			index, ok := strconv.parse_int(trim)
			if !ok {
				fmt.printfln("failed to parse shape index from: %q", trim)
				os.exit(1)
			}
			if len(shapes) != index {
				fmt.printfln("unexpected shape index: expected %v, got %v", len(shapes), index)
				os.exit(1)
			}
			continue
		}
		shape_row: ShapeBits
		for c, i in line {
			if c == '#' {
				shape_row += ShapeBits{i}
			}
		}
		shape_rows[shape_row_index] = shape_row
		shape_row_index += 1
		if shape_row_index == SHAPE_SIZE {
			append(&shapes, shape_rows)
			shape_row_index = 0
		}
	}
	return shapes[:]
}

create_regions :: proc(lines: []string) -> []Region {
	regions: [dynamic]Region
	for line in lines {
		if !strings.contains(line, "x") {
			continue
		}
		size_str, sep, rest := strings.partition(line, ":")
		if sep == "" {
			fmt.printfln("failed to parse size from: %q", line)
			os.exit(1)
		}
		cols_str, sep_size, rows_str := strings.partition(size_str, "x")
		if sep_size == "" {
			fmt.printfln("failed to get rows & cols from: %q", size_str)
			os.exit(1)
		}
		cols, ok_cols := strconv.parse_int(cols_str)
		rows, ok_rows := strconv.parse_int(rows_str)
		if !ok_cols || !ok_rows {
			fmt.printfln("failed to parse rows & cols from: %q %q", cols_str, rows_str)
			os.exit(1)
		}
		size := [2]int{cols, rows}
		shapes_count: [dynamic]int
		for shape_str in strings.fields_iterator(&rest) {
			count, ok := strconv.parse_int(shape_str)
			if !ok {
				fmt.printfln("failed to parse shape count from: %q", shape_str)
				os.exit(1)
			}
			append(&shapes_count, count)
		}
		append(&regions, Region{size, shapes_count[:]})
	}
	return regions[:]
}

delete_regions :: proc(regions: []Region) {
	for region in regions {
		delete(region.targets)
	}
	delete(regions)
}

part_1 :: proc(shapes: []Shape, regions: []Region) -> int {
	result := 0
	for region in regions {
		start_shape := 0
		start_coord := [2]int{0, 0}
		grid_size := region.size
		grid := make([]GridBits, grid_size.y)
		defer delete(grid)
		if shapes_fit_in_region(shapes, grid, grid_size, start_shape, start_coord) {
			result += 1
		}
	}
	return result
}

shapes_fit_in_region :: proc(
	shapes: []Shape,
	grid: []GridBits,
	grid_size: [2]int,
	start_shape: int,
	start_coord: [2]int,
) -> bool {

	return true
}

place_shape :: proc(
	grid: []GridBits,
	grid_size: [2]int,
	shape: Shape,
	start_coord: [2]int,
) -> bool {
	if out_of_bounds(grid_size, start_coord) {
		return false
	}
	if shape_overlaps(grid, shape, start_coord) {
		return false
	}
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_coord.x + col_i
			grid_row := start_coord.y + row_i
			if col_i not_in shape_row {
				continue
			}
			grid[grid_row] += {grid_col}
		}
	}
	return true
}

out_of_bounds :: proc(grid_size: [2]int, start_coord: [2]int) -> bool {
	if start_coord.x + SHAPE_SIZE > grid_size.x {
		return true
	}
	if start_coord.y + SHAPE_SIZE > grid_size.y {
		return true
	}
	return false
}

shape_overlaps :: proc(grid: []GridBits, shape: Shape, start_coord: [2]int) -> bool {
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_coord.x + col_i
			grid_row := start_coord.y + row_i
			if col_i not_in shape_row {
				continue
			}
			if grid_col in grid[grid_row] {
				return true
			}
		}
	}
	return false
}

remove_shape :: proc(grid: []GridBits, shape: Shape, start_coord: [2]int) {
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_coord.x + col_i
			grid_row := start_coord.y + row_i
			if col_i not_in shape_row {
				continue
			}
			grid[grid_row] -= {grid_col}
		}
	}
}

rotate_shape_clockwise :: proc(shape: Shape) -> Shape {
	rotated: Shape
	for row_i in 0 ..< SHAPE_SIZE {
		for shape_row, srow_i in shape {
			if row_i not_in shape_row {
				continue
			}
			rotated[row_i] += {SHAPE_SIZE - 1 - srow_i}
		}
	}
	return rotated
}

flip_shape :: proc(shape: Shape) -> Shape {
	flipped: Shape
	for row_i in 0 ..< SHAPE_SIZE {
		flipped[SHAPE_SIZE - 1 - row_i] = shape[row_i]
	}
	return flipped
}
