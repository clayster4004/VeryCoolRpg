// Seed irandom
randomize();

grid_width = 10;
grid_height = 10;
cell_size = 16;

selected_tile = noone;
highlight = noone;
board = noone;

create_board();


// Create the board, and add the tile objects on the board
function create_board() {
    board = array_create(grid_width);

    for (var col = 0; col < grid_width; col++) {
        board[col] = array_create(grid_height);
        
        for (var row = 0; row < grid_height; row++) {
            var tile_objects = get_possible_tiles(board, col, row);
            var tile_object = pick_random_tile(tile_objects);

            var tile = instance_create_layer(
                x + (col * cell_size),
                y + (row * cell_size),
                "Tiles",
                tile_object
            );

            tile.col = col;
            tile.row = row;

            board[col][row] = tile;
        }
    }
} 


// Gets possible tiles based on surroundings
function get_possible_tiles(board, col, row) {
    var tile_objects = [obj_skull, obj_bow, obj_heart, obj_sword];
    
    // Check left
    if (col > 1) {
        if (board[col - 1][row].object_index == board[col - 2][row].object_index) {
            var banned_tile = board[col - 1][row].object_index;
            var index = find_in_array(tile_objects, banned_tile);

            if (index != -1) {
                array_delete(tile_objects, index, 1);
            }
        }
    }
    
    // Check above
    if (row > 1) {
        if (board[col][row - 1].object_index == board[col][row - 2].object_index) {
            var banned_tile = board[col][row - 1].object_index;
            var index = find_in_array(tile_objects, banned_tile);

            if (index != -1) {
                array_delete(tile_objects, index, 1);
            }
        }
    }
    
    return tile_objects;
}


// Find the index of a value in an array
function find_in_array(arr, value) {
    for (var i = 0; i < array_length(arr); i++) {
        if (arr[i] == value) {
            return i;
        }
    }
    return -1;
}


// Pick a random tile from the list of tiles
function pick_random_tile(tile_objects) {
    var tile_index = irandom(array_length(tile_objects) - 1);
    return tile_objects[tile_index];
}


// Highlight a tile or swap tiles if possible
function select_tile(tile) {
    if (selected_tile == noone) {
        selected_tile = tile;
        move_highlight(tile);
    } else {
        if (valid_move(selected_tile, tile)) {
            if (swap_would_create_match(selected_tile, tile)) {
                swap_tiles(selected_tile, tile);
                process_match(selected_tile, tile);
                selected_tile = noone;
                destroy_highlight();
            } else {
                selected_tile = tile;
                move_highlight(tile);
            }
        } else {
            selected_tile = tile;
            move_highlight(tile);
        }
    }
}


// Returns true if both passed tiles are in the same row or column
function valid_move(tile_a, tile_b) {
    if (tile_a.col == tile_b.col || tile_a.row == tile_b.row) {
        return true;
    }
    return false;
}


// Temporarily swap, check for match, then undo
function swap_would_create_match(tile_a, tile_b) {
    var swap_info = simulate_swap(tile_a, tile_b);

    var result = is_match(tile_a) || is_match(tile_b);

    undo_simulated_swap(tile_a, tile_b, swap_info);

    return result;
}


// Simulate the swap without moving x/y visually
function simulate_swap(tile_a, tile_b) {
    var swap_info = {
        a_col: tile_a.col,
        a_row: tile_a.row,
        b_col: tile_b.col,
        b_row: tile_b.row
    };

    tile_a.col = swap_info.b_col;
    tile_a.row = swap_info.b_row;

    tile_b.col = swap_info.a_col;
    tile_b.row = swap_info.a_row;

    board[tile_a.col][tile_a.row] = tile_a;
    board[tile_b.col][tile_b.row] = tile_b;

    return swap_info;
}


// Undo the simulated swap
function undo_simulated_swap(tile_a, tile_b, swap_info) {
    tile_a.col = swap_info.a_col;
    tile_a.row = swap_info.a_row;

    tile_b.col = swap_info.b_col;
    tile_b.row = swap_info.b_row;

    board[tile_a.col][tile_a.row] = tile_a;
    board[tile_b.col][tile_b.row] = tile_b;
}


// Check if this tile is part of a match 3
function is_match(tile) {
    var horizontal_count = 1;
    var vertical_count = 1;

    horizontal_count += count_matching_direction(tile, -1, 0); // left
    horizontal_count += count_matching_direction(tile, 1, 0);  // right

    vertical_count += count_matching_direction(tile, 0, -1); // up
    vertical_count += count_matching_direction(tile, 0, 1);  // down

    return horizontal_count >= 3 || vertical_count >= 3;
}


// Count matching tiles in one direction
function count_matching_direction(tile, col_dir, row_dir) {
    var count = 0;

    var check_col = tile.col + col_dir;
    var check_row = tile.row + row_dir;

    while (
        check_col >= 0 && check_col < grid_width &&
        check_row >= 0 && check_row < grid_height
    ) {
        var check_tile = board[check_col][check_row];

        if (check_tile.object_index != tile.object_index) {
            break;
        }

        count++;

        check_col += col_dir;
        check_row += row_dir;
    }

    return count;
}


// Move the highlight object to the passed in tile
function move_highlight(tile) {
    if (highlight == noone) {
        highlight = instance_create_layer(tile.x, tile.y, "Highlights", obj_match3_highlight);
    } else {
        highlight.x = tile.x;
        highlight.y = tile.y;
    }
}


// Get rid of the highlight object
function destroy_highlight() {
    if (highlight != noone) {
        instance_destroy(highlight);
        highlight = noone;
    }
}


// This will change the position of tile_a with tile_b
function swap_tiles(tile_a, tile_b) {
    var tile_a_column = tile_a.col;
    var tile_a_row = tile_a.row;
    
    var tile_b_column = tile_b.col;
    var tile_b_row = tile_b.row;
    
    tile_a.col = tile_b_column;
    tile_a.row = tile_b_row;
    
    tile_b.col = tile_a_column;
    tile_b.row = tile_a_row;
    
    tile_a.x = x + (tile_a.col * cell_size);
    tile_a.y = y + (tile_a.row * cell_size);
    
    tile_b.x = x + (tile_b.col * cell_size);
    tile_b.y = y + (tile_b.row * cell_size);
    
    
    board[tile_a.col][tile_a.row] = tile_a;
    board[tile_b.col][tile_b.row] = tile_b;
}


function process_match(tile_a, tile_b) {
    match_vertical_up(tile_a);
    match_vertical_up(tile_b);
}


// The issue here is that it is taking the wrong tile but looking above the correct one.
function match_vertical_up(tile) {
    // Get the two tiles above
    tile_above_1 = board[tile.col][tile.row - 1];
    tile_above_2 = board[tile.col][tile.row - 2];
    show_debug_message(tile.object_index);
    show_debug_message(tile_above_1.object_index);
    show_debug_message(tile_above_2.object_index);
    if (tile_above_1.object_index == tile.object_index && tile_above_2.object_index == tile.object_index) {
        show_debug_message("It is a match");
        return true;
    }
}


function match_vertical_down(tile) {
    //TODO: something
} 


function match_horizontal_right(tile) {
    //TODO: something
}


function match_horizontal_left(tile) {
    //TODO: something
}


function match_vertical_split(tile) {
    //TODO: something
}


function match_horizontal_split(tile) {
    //TODO: something
}

