/**
  2d Module which creates a circle arc segment defined by the diameter and two angles.
 
  arguments:
   - d: diameter
   - a1: angle1
   - a2: angle2
 */
module circle_arc(d = 20, a1 = 0, a2 = 360) {
    r = d / 2;
    difference() {
        circle(d = d);
        if (a1 % 360 != a2 % 360) {
            angles=[ for ( a = [a1:45:a2-10]) a, a2 ];
            echo (angles);
            coords=[ [0,0], for (th=angles) [d*cos(th), d*sin(th)] ];
            polygon(coords);
        }
    }
}

/**
  A completely inefficent but convinient way to alter imported stl files. It allows to remove, scale
  and multiply segments along the X-axis of an object.
  
  arguments: 
    - x1: X coordinate of the start of the segment
    - x2: X coordinate of the end of the segment
    - n: number of segments
    - scale: scale of the segment
*/
module slice(x1=0,x2=10,n=1,scale=1.0){
    w = x2 - x1;
    intersection() {
        children();
        translate([-500+x1,0,0]) cube([1000,1000,1000], center=true);
    }
    translate([-w + n*w*scale,0,0])
    intersection() {
        children();
        translate([500+x2,0,0]) cube([1000,1000,1000], center=true);
    }
    
    if(n > 0) {
        for(i=[0:n-1]) {
            translate([x1 + i*w*scale,0,0])
            scale([scale, 1.0, 1.0]) translate([-x1,0,0]) intersection() {
                children();
                translate([w/2+x1,0,0]) cube([w,1000,1000], center=true);
            }
        }
    }
}

/**
  arguments:
    - size: cube size as array
    - center: center the cube
    - centerXY: center the cube in the XY plane
    - r: corner radius
    - flat: only round sides, top and bottom flat
 */
module rounded_cube(size, center=false, centerXY=false, r=3, flat=false) {
    centerXY = center ? true : centerXY;
    if(flat) {
        hull() {
            for ( x = [0 : 1] ){
                for ( y = [0 : 1] ){
                    translate([
                        r+x*(size[0]-2*r)-(centerXY ? size[0]/2 : 0),
                        r+y*(size[1]-2*r)-(centerXY ? size[1]/2 : 0),
                        -(center ? size[2]/2 : 0)]) cylinder(h = size[2], r=r);
                }
            }
        }
    } else {
        hull() {
            for ( x = [0 : 1] ){
                for ( y = [0 : 1] ){
                    for ( z = [0 : 1] ){
                        translate([
                            r+x*(size[0]-2*r)-(centerXY ? size[0]/2 : 0),
                            r+y*(size[1]-2*r)-(centerXY ? size[1]/2 : 0),
                            r+z*(size[2]-2*r)-(center ? size[2]/2 : 0)]) sphere(r=r);
                    }
                }
            }
        }
    }
}


module hsw_peg(h=10, d1=15.4, d2=14.9) {
    difference() {
        hull() {
            cylinder(d=d1, h=h/2, $fn=6);
            translate([0,sin(60)*(d1-d2)/2,0]) cylinder(d=d2, h=h, $fn=6);
        }
        cylinder(d=3.7, h=2*h-2, center=true, $fn=60);
    }
}


module in_all_corners(size=[100,100], mask=[0:3], rotate=false) {
    xs = [-size[0]/2, size[0]/2];
    ys = [-size[1]/2, size[1]/2];
    xys = [ for (x=xs) for(y=ys) [x,y] ];
    rs = [0, 270, 90, 180];
    
    for(i = mask) {
        translate(xys[i]) {
            if(rotate) {
                rotate([0,0,rs[i]]) children();
            } else {
                children();
            }
        }
    }
}

module _extrude_case(height=100, wall=3, lid=true, lid_height=0) {
    translate([0,0,lid ? wall+height+ (lid_height > 0 ? lid_height : 0) : 0]) linear_extrude(wall) children();
    translate([0,0,lid ? wall+height : wall]) linear_extrude(lid ? lid_height : height) difference() {
        children();
        offset(lid ? -2*wall : -wall) children();
    }
    if(lid) {
        if(lid_height > 0) {
            translate([0,0,wall+height-2 ]) linear_extrude(lid_height+2) difference() {
                offset(-wall-0.5) children();
                offset(-wall-0.5-wall) children();
            }
        } else {
            translate([0,0,height]) linear_extrude(wall) offset(-wall-0.5) children();
        }
    }
}

module case(size=[100, 100, 100], r=2, wall=3, lid=false, screw_offset=1, lid_height=0, screw_post_height=5) {
    size2d = [size[0]-2*r+2*wall, size[1]-2*r+2*wall];

    difference() {
        union() {
            _extrude_case(height=size[2], wall=wall, lid=lid, lid_height=lid_height) {
                hull() in_all_corners(size2d) circle(r=r);
            }
            
           
            translate([0,0,lid ? size[2]-screw_post_height+wall : wall]) 
            linear_extrude(lid ? screw_post_height + lid_height : size[2]-screw_post_height) intersection() {
                in_all_corners([size[0]-10+2*screw_offset, size[1]-10+2*screw_offset]) {
                    difference() {
                        circle(d=10);
                        circle(d=3.5);
                    }
                }
                offset(-wall-(lid ? 0.5 : 0)) hull() in_all_corners(size2d) circle(r=r);
            }
        }
        #if(!lid) translate([0,0,size[2]-screw_post_height-6])  
        in_all_corners([size[0]-10+2*screw_offset, size[1]-10+2*screw_offset], rotate=true) rotate([0,0,45]) linear_extrude(3) {
            $fn=6;
            circle(d=6.25);
            translate([5,0]) square([10, 5.5], center=true);
        }
        if (lid) translate([0,0,2*wall+size[2]+(lid_height > 0 ? lid_height : 0)-3.5]) 
        #linear_extrude(3.6) in_all_corners([size[0]-10+2*screw_offset, size[1]-10+2*screw_offset]) {
            circle(d=6.25);
        }
        linear_extrude(size[2]+2*wall) {
            in_all_corners([size[0]-10+2*screw_offset, size[1]-10+2*screw_offset]) circle(d=3.5);
        }
    }
}

/**
  Creates a tube by hulling the child geometry between each pair of adjacent elements.

  arguments:
   - spec: list of element specifications; each element is [translation, scale, rotation]
     - translation: required 3d vector, or a number interpreted as a z offset
     - scale: optional 3d vector or number for uniform scaling; defaults to 1
     - rotation: optional 3d vector in degrees, or a number interpreted as a z rotation; defaults to [0, 0, 0]

  At least two element specifications are required.
 */
module tube(spec) {
    if (len(spec) < 2) {
        echo("WARNING: tube() needs at least two elements");
    }
    for (i = [0 : len(spec) - 2]) {
        hull() {
            for (j = [i : i + 1]) {
                t = spec[j][0];
                s = len(spec[j]) > 1 ? spec[j][1] : 1;
                r = len(spec[j]) > 2 ? spec[j][2] : [0, 0, 0];

                translate_vec = is_num(t) ? [0, 0, t] : t;
                scale_vec = is_num(s) ? [s, s, s] : s;
                rotate_vec = is_num(r) ? [0, 0, r] : r;

                translate(translate_vec)
                    rotate(rotate_vec)
                        scale(scale_vec)
                            children();
            }
        }
    }
}