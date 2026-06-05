var col = floor((mouse_x - x) / cell_size);
var row = floor((mouse_y - y) / cell_size);

var clicked_tile = board[col][row];
select_tile(clicked_tile);