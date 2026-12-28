// Open-front cabinet insert, dimensions in mm
height = 469.9;
width = 101.6;
depth = 250; // depth = 279.4 but x1carbon max is 256
part = "assembly"; // [assembly, top, bottom]

joint_width = 14;
joint_thickness = 3;
dovetail_width = 8;
dovetail_height = 4;
dovetail_angle = 20;
dovetail_clearance = 0.25;

wall = 2.4;
shelf_thickness = 6;
// Slight offset to prevent Z-fighting
epsilon = 0.01;

// Too large for single print, need to do in pieces and join
split_height = height / 2;

module cabinet() {
    union() {
        difference() {
            cube([width, depth, height]);
            translate([wall, -epsilon, wall])
                cube([width-2*wall, depth-wall+epsilon, height-2*wall]);
        }
        translate([0, 0, height * 0.66])
            cube([width, depth, shelf_thickness]);
    }
}

module dovetail(
    length = 100,
    width = dovetail_width,
    height = dovetail_height,
    angle = dovetail_angle,
    clearance = dovetail_clearance,
    female = false
) {
    assert(angle > 0 && angle < 90, "Invalid angle");
    assert(clearance >= 0, "Clearance must be nonnegative");
    c = female ? clearance : 0;
    offset_x = height * tan(angle);
    neck_width = width - 2 * offset_x;

    assert(neck_width > 0, "Invalid dovetail dimensions");
    linear_extrude(height = length)
        offset(delta = c)
            polygon(points = [
                [-neck_width / 2, 0],
                [ neck_width / 2, 0],
                [ width / 2, height],
                [-width / 2, height]
            ]);
}

module reinforcement(h) {
    for (x = [0, width - joint_width])
        translate([x, 0, 0])
            cube([joint_width, depth, h]);
}

// Rotate the profile upright and extrude from back to front.
// Extend only the cutters past both ends to open the channels.
module rails(female = false) {
    extra = female ? epsilon : 0;
    for (x = [joint_width/2, width - joint_width/2])
        translate([x, depth + extra, 0])
            rotate([90, 0, 0])
                dovetail(length = depth + 2*extra, female = female);
}

module bottom() {
    union() {
        intersection() {
            cabinet();
            cube([width, depth, split_height]);
        }
        translate([0, 0, split_height - joint_thickness])
            reinforcement(joint_thickness);
        translate([0, 0, split_height])
            rails();
    }
}

module top() {
    difference() {
        union() {
            intersection() {
                translate([0, 0, -split_height])
                    cabinet();
                cube([width, depth, height - split_height]);
            }
            reinforcement(joint_thickness + dovetail_height);
        }
        rails(female = true);
    }
}

if (part == "assembly" || part == "all") {
    bottom();
    translate([0, 0, split_height]) top();
} else if (part == "bottom")
    bottom();
else if (part == "top")
    top();
else
    assert(false, str("Unknown part: ", part));
