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
        for (var row = 0; row < grid_height; row++) {
        
            var tile_objects = get_possible_tiles(board, col, row);
            var tile_object = pick_random_tile(tile_objects);
        
            // x,y (pixel_x, pixel_y) is just top left of the object, so it starts as [0,0], which is where the origin of my tile sprites is. 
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


// Gets possible tile locations based on surroundings (useful when creating the board
function get_possible_tiles(board, col, row) {
    tile_objects = [obj_skull, obj_bow, obj_heart, obj_sword];
    
    // Check if you are creating a match to the left
    if (col > 1) {
        if (board[col-1][row].object_index == board[col-2][row].object_index) {
            var tile_object = board[col-1][row].object_index;
            index = find_in_array(tile_objects, tile_object);
            array_delete(tile_objects, index, 1);
        }   
    }
    
    // Check if you are creating a match above
    if (row > 1) {
        if (board[col][row-1].object_index == board[col][row-2].object_index) {
            var tile_object = board[col][row-1].object_index;
            index = find_in_array(tile_objects, tile_object);
            array_delete(tile_objects, index, 1);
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

// check to see if there is a match3 containing either passed tiles
function is_swap_matched(tile_a, tile_b) {
    show_debug_message(tile_a.col);
    show_debug_message(tile_a.row);
    
    show_debug_message(tile_b.col);
    show_debug_message(tile_b.row);
    
    result = match_vertical_up(tile_a);
    
    return true;
}


// Highlight a tile or swap tiles if possible
function select_tile(tile) {
    if (selected_tile != noone) {
        // Ensure tile is within one block
        var col_diff = abs(selected_tile.col - tile.col);
        var row_diff = abs(selected_tile.row - tile.row);

        if (col_diff + row_diff == 1) {
            // Make sure a match was made
            if (is_swap_matched(selected_tile, tile)) {
                swap_tiles(selected_tile, tile);
                selected_tile = noone;
                destroy_highlight();    
            } else {
                // Don't swap the tiles
                // TODO: Here I am eventually going to need some animation to put the tile back in its original spot... leave the highlight on it?
            }
        } else {
            selected_tile = tile;
            move_highlight(tile);
        }
    } else {
        selected_tile = tile;
        move_highlight(tile);
    }
    return;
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

