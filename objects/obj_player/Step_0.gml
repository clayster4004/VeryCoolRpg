right_key = keyboard_check(vk_right);
left_key = keyboard_check(vk_left);
up_key = keyboard_check(vk_up);
down_key = keyboard_check(vk_down);

x_speed = (right_key - left_key) * move_speed;
y_speed = (down_key - up_key) * move_speed;

// Set sprite
mask_index = sprite[DOWN];
if (y_speed == 0) {
	if (x_speed > 0) { face = RIGHT; }
	if (x_speed < 0) { face = LEFT; }
}
if (x_speed > 0 && face == LEFT) { face = RIGHT };
if (x_speed < 0 && face == RIGHT) { face = LEFT };

if (x_speed == 0) {
	if (y_speed > 0) { face = DOWN; }
	if (y_speed < 0) { face = UP; }
}
if (y_speed > 0 && face == UP) { face = DOWN };
if (y_speed < 0 && face == DOWN) { face = UP };

sprite_index = sprite[face];

// Collisions
if place_meeting(x + x_speed, y, obj_wall) {
	x_speed = 0;
}

if place_meeting(x, y + y_speed, obj_wall) {
	y_speed = 0;
}	

// Move the player
x += x_speed;
y += y_speed;

// Animate
if x_speed == 0 && y_speed == 0 {
	image_index = 0;
}








