//var col = floor((mouse_x - x) / cell_size);
//var row = floor((mouse_y - y) / cell_size);
//
//if (col >= 0 && col < grid_width && row >= 0 && row < grid_height) {
    //var clicked_tile = board[col][row];
    //select_tile(clicked_tile);
    //show_debug_message(clicked_tile);
    //show_debug_message(clicked_tile.col);
    //show_debug_message(clicked_tile.row);
    //show_debug_message(clicked_tile.object_index);
//}

var col = floor((mouse_x - x) / cell_size);
var row = floor((mouse_y - y) / cell_size);

var clicked_tile = board[col][row];
select_tile(clicked_tile);