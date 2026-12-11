package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

INPUT_FILE :: "input.txt"
SHAPE_SIZE :: 3

Shape :: [SHAPE_SIZE]ShapeBits
ShapeBits :: bit_set[0 ..< SHAPE_SIZE;u8]
Variants :: struct {
	shapes: [8]Shape,
	count:  int,
}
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

	variants := make([]Variants, len(shapes))
	defer delete(variants)
	for shape, i in shapes {
		variants[i] = shape_variants(shape)
	}

	regions := create_regions(lines)
	defer delete_regions(regions)

	fmt.println(part_1(shapes, variants, regions))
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

shape_variants :: proc(shape: Shape) -> Variants {
	variants: [8]Shape
	variants[0] = shape
	count := 1
	for _ in 1 ..< 4 {
		rotated := rotate_shape_clockwise(variants[count - 1])
		if slice.contains(variants[:count], rotated) {
			break
		}
		variants[count] = rotated
		count += 1
	}
	for variant in variants[:count] {
		flipped := flip_shape(variant)
		if slice.contains(variants[:count], flipped) {
			continue
		}
		variants[count] = flipped
		count += 1
	}
	return {variants, count}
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
		targets: [dynamic]int
		for shape_str in strings.fields_iterator(&rest) {
			count, ok := strconv.parse_int(shape_str)
			if !ok {
				fmt.printfln("failed to parse shape count from: %q", shape_str)
				os.exit(1)
			}
			append(&targets, count)
		}
		append(&regions, Region{size, targets[:]})
	}
	return regions[:]
}

delete_regions :: proc(regions: []Region) {
	for region in regions {
		delete(region.targets)
	}
	delete(regions)
}

part_1 :: proc(shapes: []Shape, variants: []Variants, regions: []Region) -> int {
	result := 0
	shapes_area := make([]int, len(shapes))
	defer delete(shapes_area)
	for shape, i in shapes {
		shapes_area[i] = shape_area(shape)
	}
	for region in regions {
		grid_size := region.size
		req_area := 0
		for target, j in region.targets {
			req_area += shapes_area[j] * target
		}
		if req_area > grid_size.x * grid_size.y {
			continue
		}
		grid := make([]GridBits, grid_size.y)
		defer delete(grid)
		shapes_count := make([]int, len(region.targets))
		defer delete(shapes_count)
		start_shape := 0
		start_pos := [2]int{0, 0}
		if shapes_fit_in_region(
			variants,
			grid,
			grid_size,
			region.targets,
			shapes_count,
			start_shape,
			start_pos,
		) {
			result += 1
		}
	}
	return result
}

shape_area :: proc(shape: Shape) -> int {
	area := 0
	for row in shape {
		area += card(row)
	}
	return area
}


shapes_fit_in_region :: proc(
	variants: []Variants,
	grid: []GridBits,
	grid_size: [2]int,
	targets: []int,
	shapes_count: []int,
	start_shape: int,
	start_pos: [2]int,
) -> bool {
	if all_match(shapes_count, targets) {
		return true
	}
	if targets[start_shape] == shapes_count[start_shape] {
		return shapes_fit_in_region(
			variants,
			grid,
			grid_size,
			targets,
			shapes_count,
			start_shape + 1,
			{0, 0},
		)
	}
	if out_of_bounds_bot(grid_size, start_pos.y) {
		return false
	}
	next_pos := start_pos
	if out_of_bounds_right(grid_size, next_pos.x + 1) {
		next_pos.x = 0
		next_pos.y += 1
	} else {
		next_pos.x += 1
	}
	start_variants := variants[start_shape]
	for shape in start_variants.shapes[:start_variants.count] {
		ok := place_shape(grid, grid_size, shape, start_pos)
		if !ok {
			continue
		}
		shapes_count[start_shape] += 1
		fits := shapes_fit_in_region(
			variants,
			grid,
			grid_size,
			targets,
			shapes_count,
			start_shape,
			next_pos,
		)
		if fits {
			return true
		}
		remove_shape(grid, shape, start_pos)
		shapes_count[start_shape] -= 1
	}
	return shapes_fit_in_region(
		variants,
		grid,
		grid_size,
		targets,
		shapes_count,
		start_shape,
		next_pos,
	)
}

all_match :: proc(numbers: []int, targets: []int) -> bool {
	for target, i in targets {
		if numbers[i] != target {
			return false
		}
	}
	return true
}

out_of_bounds_right :: proc(grid_size: [2]int, start_col: int) -> bool {
	return start_col + SHAPE_SIZE > grid_size.x
}

out_of_bounds_bot :: proc(grid_size: [2]int, start_row: int) -> bool {
	return start_row + SHAPE_SIZE > grid_size.y
}

place_shape :: proc(grid: []GridBits, grid_size: [2]int, shape: Shape, start_pos: [2]int) -> bool {
	if out_of_bounds_right(grid_size, start_pos.x) || out_of_bounds_bot(grid_size, start_pos.y) {
		return false
	}
	if shape_overlaps(grid, shape, start_pos) {
		return false
	}
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_pos.x + col_i
			grid_row := start_pos.y + row_i
			if col_i not_in shape_row {
				continue
			}
			grid[grid_row] += {grid_col}
		}
	}
	return true
}

shape_overlaps :: proc(grid: []GridBits, shape: Shape, start_pos: [2]int) -> bool {
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_pos.x + col_i
			grid_row := start_pos.y + row_i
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

remove_shape :: proc(grid: []GridBits, shape: Shape, start_pos: [2]int) {
	for shape_row, row_i in shape {
		for col_i in 0 ..< SHAPE_SIZE {
			grid_col := start_pos.x + col_i
			grid_row := start_pos.y + row_i
			if col_i not_in shape_row {
				continue
			}
			grid[grid_row] -= {grid_col}
		}
	}
}
