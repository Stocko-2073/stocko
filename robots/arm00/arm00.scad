include <../../lib/globals.scad>
include <BOSL2/std.scad>
include <BOSL2/screws.scad>
include <BOSL2/gears.scad>
include <BOSL2/ball_bearings.scad>
include <BOSL2/rounding.scad>
include <../../lib/as5600.scad>

$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;$slop=0.2;
_6007ZZ=ball_bearing_info("6007ZZ");
_688ZZ=[8,16,5,true,false,0,0]; // ID, OD, width, shielded, flanged, flange OD, flange width
wall=2;
motor_recess=0.8;
horn_recess=2.5;
jaw_t=3; // gripper arms, gears and idlers
grip_nut_recess=3;
grip_bolt_l=2*ceil((jaw_t+6-grip_nut_recess)/2); // M3 pivot bolts, rounded up to 2 mm lengths
echo("grip_bolt_l",grip_bolt_l);

// M3 DIN 985: https://www.asmc.net/product_images/ASMC_reference_full/metnutd985.pdf
// Bearing face at BOT, nylon collar at TOP; collar and insert details are approximate.
module m3_nyloc_nut(thread=true,anchor=CENTER,spin=0,orient=UP) {
    attachable(anchor,spin,orient,d=5.5/cos(30),l=4) {
        down(2) union() {
            color("#888") union() {
                nut("M3",thickness=2.4,nutwidth=5.5,thread=thread,
                    bevel1=true,bevel2=false,ibevel2=false,anchor=BOT,$slop=0);
                up(2.4-ep) difference() {
                    cyl(d=5.5,h=1.6+ep,rounding2=0.4,anchor=BOT);
                    down(ep) cyl(d=4.3,h=1.6+ep*3,anchor=BOT);
                }
            }
            color("#36b") up(2.4) tube(od=4.3,id=3,h=1.3,anchor=BOT);
        }
        children();
    }
}
// !m3_nyloc_nut();

// https://en.robotis.com/data/item/explain/1893207946_3f718e6b_xl330.png
// Horn face at the origin, shaft along +Z, case extending toward -Y and -Z.
// Idler anchor follows the rear mounting face (case or disk), pointing along -Z.
// drive rotates the disks and their attachment frames about +Z, in degrees.
// horn=false removes the stock horn and its screw, retaining the "horn" mounting frame.
// Undimensioned recesses, seams and screw pilot depths are approximate.
module xl330(anchor="horn",spin=0,orient=UP,idler_disk=false,drive=0,simple=false,horn=true) {
    size=[20,34,23];
    screws=[[-8.4,4.5],[8.4,4.5],[-8.4,-19.5],[5,-22.5]];
    anchors=[
        named_anchor("horn",[0,0,0],UP,drive),
        named_anchor("idler",[0,0,idler_disk?-29:-26],DOWN,idler_disk?-drive:0)
    ];
    attachable(anchor,spin,orient,size=size,cp=[0,-7.5,-14.5],anchors=anchors) {
        if (simple) {
            color("#333") difference() {
                fwd(7.5) down(3) cuboid(size,anchor=TOP);
                if (!horn) down(3-ep) {
                    cyl(d=8,h=3+ep,anchor=TOP);
                    cyl(d=2.64,h=7+ep,anchor=TOP);
                }
            }
            color("#444") zrot(drive) {
                if (horn) cyl(d=16,h=3,anchor=TOP);
                if (idler_disk) down(26) cyl(d=16,h=3,anchor=TOP);
            }
        } else union() {
            color("#333") difference() {
                fwd(7.5) down(3) cuboid(size,chamfer=0.8,edges="Z",anchor=TOP);
                if (!horn) down(3-ep) {
                    cyl(d=8,h=3+ep,anchor=TOP);
                    cyl(d=2.64,h=7+ep,anchor=TOP);
                }

                // 16 x 30 mounting pattern; stepped entries from drawing details A/B.
                fwd(7.5) grid_copies([16,30],n=2) {
                    down(3-ep) cyl(d=1.6,h=8+ep,anchor=TOP);
                    down(3-ep) cyl(d=2,h=3.5+ep,anchor=TOP);
                    down(26+ep) cyl(d=1.6,h=8+ep,anchor=BOT);
                    down(26+ep) cyl(d=2,h=4.5+ep,anchor=BOT);
                }

                fwd(7.5) zcopies([-7,-21]) difference() {
                    cuboid([size.x+ep*2,size.y+ep*2,0.2]);
                    cuboid([size.x-0.5,size.y-0.5,0.2+ep*2],chamfer=0.8,edges="Z");
                }

                xflip_copy() right(10+ep) fwd(9) down(26+ep)
                    cuboid([4+ep,10.4,9.2+ep],anchor=RIGHT+BOT);

                // Rear idler seat.
                down(26+ep) {
                    cyl(d=14,h=0.4+ep,anchor=BOT);
                    cyl(d=10,h=0.9+ep,anchor=BOT);
                    cyl(d=7,h=1.4+ep,anchor=BOT);
                    cyl(d=2.6,h=4+ep,anchor=BOT);
                }

                for (p=screws) move([p.x,p.y,-3+ep])
                    cyl(d=3.4,h=1.6+ep,anchor=TOP);
                fwd(15.5) down(3-ep)
                    cuboid([13.4,5.8,0.2+ep],rounding=0.5,edges="Z",anchor=TOP);
                back(8.5) down(26+ep) cuboid([5.2,2,0.6+ep],anchor=BOT);
            }

            zrot(drive) {
                if (horn) color("#444") difference() {
                    cyl(d=16,h=3+ep,chamfer=0.15,anchor=TOP);
                    up(ep) zrot_copies(n=4) right(6)
                        cyl(d=1.6,h=3+ep*2,anchor=TOP); // PCD 12, M2 tapping screws
                    up(ep) cyl(d=4.2,h=1.8+ep,anchor=TOP);
                    up(ep) cyl(d=2+$slop,h=3+ep*2,anchor=TOP);
                }
                if (horn) color("#888") down(0.3)
                    screw("M2",l=4,head="pan",drive="phillips",thread=false,anchor="head_top");

                if (idler_disk) color("#444") down(29) xrot(180) difference() {
                    cyl(d=16,h=3+ep,chamfer=0.15,anchor=TOP);
                    up(ep) zrot_copies(n=4) right(6)
                        cyl(d=1.6,h=3+ep*2,anchor=TOP); // PCD 12, M2 tapping screws
                    up(ep) cyl(d=6,h=3+ep*2,anchor=TOP); // idler cap opening
                }
            }

            color("#777") for (p=screws) move([p.x,p.y,-3.2]) difference() {
                screw("M1.6",l=4,head="pan",thread=false,anchor="head_top");
                up(ep) cuboid([2,0.4,0.7+ep],anchor=TOP);
                up(ep) cuboid([0.4,2,0.7+ep],anchor=TOP);
            }

            // JST B3B-EH-A headers: mating direction -Z, open sides facing outward.
            // https://www.jst-mfg.com/product/pdf/eng/eEH.pdf
            // Guide-tab and wall details are approximate.
            xflip_copy() right(9.8) fwd(9) down(26-9.2) {
                color("#ddd") difference() {
                    cuboid([3.8,10,6],anchor=RIGHT+TOP);
                    down(6+ep) left(0.6)
                        cuboid([2.6,8.8,4.2+ep],anchor=RIGHT+BOT);
                    down(6+ep) right(ep)
                        cuboid([0.6+ep*2,7,4.2+ep],anchor=RIGHT+BOT);
                }
                color("#bbb") left(2.2) down(1.8-ep) ycopies(2.5,n=3)
                    cuboid([0.64,0.64,3.3+ep],anchor=TOP);
            }

            color("#aaa") fwd(15.5) down(3.05)
                cuboid([13.2,5.6,0.15+ep],rounding=0.4,edges="Z",anchor=TOP);
            color("#a43") back(8.5) down(25.9) cuboid([5,1.8,0.5+ep],anchor=BOT);
        }
        children();
    }
}

// !xl330();

// Corvid's tested micro_servo_horn() insert, registered to the stock horn face,
// and the cut for its retaining screw, which seats 1.65 below that face.
module horn_insert() {
    down(2.9) intersection() {
        xrot(90) import("../corvid/xl330-horn.stl",convexity=10);
        up(1.25) cyl(d=8,h=4,anchor=TOP);
    }
    down(2.4) cyl(d=9.7,h=2.4+ep,chamfer1=1,anchor=BOT);
}
module horn_insert_neg() down(1.65) {
    cyl(d=2.64,h=4+ep,anchor=TOP);
    cuboid([1.45,2.1,4+ep],rounding=0.2,edges="Z",anchor=TOP+BACK);
    cyl(d=6,h=20,anchor=BOT); // screw head, out through the gear
}

module base_motor_gear(anchor="horn",spin=0,orient=UP) {
    anchors=[
        named_anchor("horn",[0,0,0]),
        named_anchor("screw",[0,0,-1.65])
    ];
    attachable(anchor,spin,orient,d=14,l=10,cp=[0,0,5],anchors=anchors) {
        color("#6ba") difference() {
            union() {
                horn_insert();
                spur_gear(mod=1,teeth=14,thickness=10,anchor=BOT);
            }
            horn_insert_neg();
        }
        children();
    }
}
// !xrot(180) base_motor_gear(anchor=TOP); // print

module base(anchor,orient,spin) {
    d=_6007ZZ[1]+wall*2;
    l=5+_6007ZZ[2]+wall*3;
    anchors=[
        named_anchor("motor",rot=back(43+$slop)*up(10.5+wall),flip=true)
    ];
    attachable(anchor,orient,spin,d=d,l=l,anchors=anchors) {
        color("#ccc") diff() {
            down(l/2) {
                tag("remove") left(1.5) cuboid([10,100,8],anchor=FWD+BOT);
                cuboid([34+wall*2,43+10+$slop+wall,23+wall],anchor=FWD+BOT);
                up(wall) tag("remove") back(43) cuboid([34+$slop*2,20+$slop*2,23+$slop*2],anchor=BOT);
            }
            cyl(d=d,l=l)
            attach(TOP,TOP,inside=true) tag("remove") cyl(d=d-wall*2+$slop,l=_6007ZZ[2]+$slop);
            attach(TOP,TOP,inside=true) tag("remove") cyl(d=_6007ZZ[1]-8,l=l);
        }
        children();
    }
}
module base_cap(anchor,orient,spin) {
    d=_6007ZZ[1]+wall*6;
    l=5+_6007ZZ[2]+wall*5;
    attachable(anchor,orient,spin) {
        color("#ddd") diff() {
            up(wall*2) {
                cyl(d=d,l=l-wall*2,rounding1=-2,anchor=TOP);
                down(l) cyl(d=d+20,l=wall*2,anchor=BOT);
            }
            down(l-wall*2) {
                tag("remove") left(1.5) cuboid([10,100,8],anchor=FWD+BOT);
                cuboid([34+wall*4,43+10+$slop+wall*2,23+wall*2],rounding=1,except=BOT,anchor=FWD+BOT);
                tag("remove") {
                    cuboid([34+wall*2+$slop*2,43+10+$slop+wall+$slop,23+wall+$slop],anchor=FWD+BOT);
                    up(wall) back(43) cuboid([34+$slop*2,20+$slop*2,23+$slop],anchor=BOT);
                    back(43+$slop) right(34/2-9.5) cyl(d=16+wall,h=30,anchor=BOT);
                }
            }
            up($slop) tag("remove") {
                cyl(d=d-wall*4+$slop*2,l=l-wall*2+$slop+ep,anchor=TOP);
                up(wall*2) cyl(d=d-wall*6-8+$slop*2,l=l-wall*2+$slop+ep,anchor=TOP);
            }
        }
        children();
    }
}

module l1(pose,anchor,orient,spin) {
    z=14;
    anchors=[
        named_anchor("j1",rot=up(wall+z+_6007ZZ[1]/2)*yrot(90)*zrot(pose[1])),
        named_anchor("motor",rot=back(43.2)*right(25)*left(10.5)*up(29.5)*zrot(270)*xrot(-90)),
        named_anchor("motor_mount",[0,43.2,52])
    ];
    attachable(anchor,orient,spin,anchors=anchors) {
        color("#6ba") difference() {
            diff() {
                up($slop) {
                    up(z-2-$slop) {
                        hull() {
                            up(_6007ZZ[1]/2+wall*2) xcyl(d=_6007ZZ[1]+wall*3.5,l=23+wall*2);
                            back(wall*0.25) cuboid([23+wall*2,_6007ZZ[1]+wall*1.5,_6007ZZ[1]/2+wall*2],anchor=BOT);
                        }
                        up(1) back(_6007ZZ[1]/2+wall)
                            cuboid([23+wall*2,20,34+7+wall],anchor=BOT+FWD,chamfer=20,edges=[BACK+BOT]);
                        tag("remove") {
                            up(_6007ZZ[1]/2+wall+2) {
                                xcyl(d=_6007ZZ[1]+$slop*2,l=_6007ZZ[2]+$slop*2);
                                xcyl(d=_6007ZZ[1]-8,l=27);
                                cuboid([_6007ZZ[2]+$slop*2,_6007ZZ[1]+$slop*2,_6007ZZ[1]/2+wall*2+ep],anchor=TOP);
                            }
                        }
                    }
                }
                up(5) spur_gear(mod=1,teeth=73,spin=3.1,thickness=8,anchor=BOT);
                tag("remove") back(43.2) right(25) left(10.5) up(20) {
                    left(29/2) down($slop) cuboid([23+$slop*2,20+$slop*2,34+$slop*2],anchor=BOT);
                    up(9.5) {
                        xcyl(d=18,l=3,anchor=RIGHT);
                        cuboid([3,10,18],anchor=RIGHT+FWD);
                    }
                }
            }
            difference() {
                cyl(d=_6007ZZ[0]+12+$slop,l=5+3+$slop,chamfer2=2,anchor=BOT);
                up(5+$slop) cyl(d=_6007ZZ[0]+3-$slop,l=3,chamfer2=-2,anchor=BOT);
            }
            up(10.8) xflip_copy() right(13) screw_hole("M4",l=25,head="button",atype="head",counterbore=3+z,orient=TOP,anchor=BOT,$slop=0.1) 
                attach(BOT) up(20) nut_trap_side(10,"M4",spin=180);
            position("motor_mount") ycopies(16) {
                xcyl(d=2+$slop*2,l=23+wall*2+ep*2);
                xflip_copy() right(23/2+wall+ep)
                    xcyl(d=4+$slop*2,l=motor_recess+ep,anchor=RIGHT);
            }
        }
        children();
    }
}

module l1_motor_gear(anchor=BOT,spin=0,orient=UP) {
    attachable(anchor,spin,orient,d=28,l=5.5,cp=[0,0,2.75]) {
        color("#ddd") difference() {
            spur_gear(mod=1,teeth=28,spin=3,thickness=5.5,orient=DOWN,anchor=TOP);
            zrot_copies(n=4) right(6) {
                down(ep) cyl(d=2+$slop*2,l=5.5+ep*2,anchor=BOT);
                up(5.5-horn_recess) cyl(d=4+$slop*2,l=horn_recess+ep,anchor=BOT);
            }
        }
        children();
    }
}
// !l1_motor_gear(); // print

module l1_bushing() {
    color("#ddd") diff() {
        up($slop) {
            difference() {
                cyl(d=_6007ZZ[0]+12,l=5+3-$slop,chamfer2=2,anchor=BOT);
                up(5-$slop) cyl(d=_6007ZZ[0]+3,l=3,chamfer2=-2,anchor=BOT);
            }
            up(5-$slop) difference() {
                cuboid([_6007ZZ[2],_6007ZZ[1],_6007ZZ[1]/2+wall*2+ep-8],anchor=TOP);
                up(wall*2-$slop) xcyl(d=_6007ZZ[1]+$slop*2,l=_6007ZZ[2]+wall*2);
            }
            down(_6007ZZ[2]/2) cyl(d=_6007ZZ[0]-$slop,h=_6007ZZ[2]/2); 
        }
        up(10.8) xflip_copy() right(13) screw_hole("M4",l=25,head="button",atype="head",counterbore=10,orient=TOP,anchor=BOT,$slop=0.1) 
            attach(BOT) up(20) nut_trap_side(10,"M4",spin=180);
    }
}

module l1_bot() {
    diff() {
        down(_6007ZZ[2]+$slop) {
            cyl(d=_6007ZZ[0]-$slop,h=_6007ZZ[2]/2+$slop); 
            down(wall) cyl(d=_6007ZZ[0]+8,h=wall); 
        }
        up(10.8) xflip_copy() right(13) screw_hole("M4",l=25,head="button",atype="head",counterbore=10,orient=TOP,anchor=BOT,$slop=0.1) 
            attach(BOT) up(20) nut_trap_side(10,"M4",spin=180);
    }
}

module l2(anchor,orient,spin) {
    x=60;
    zz=_6007ZZ[2]/2;
    h=zz+$slop/2+wall*2+3.4+5.5;
    anchors=[
        named_anchor("motor",rot=left(x)*up(23/2+3)*zrot(180)),
        named_anchor("horn_mount",[-x,0,h]),
        named_anchor("tie_bolts",[0,0,h])
    ];
    attachable(anchor,orient,spin,anchors=anchors) {
        color("#ddd") diff() {
            // The hub halves meet at Z=0 to preserve the arm spacing when clamped.
            cyl(d=_6007ZZ[0]-$slop,l=zz+$slop/2,anchor=BOT);
            up(zz+$slop/2) {
                cyl(d=_6007ZZ[0]+16,l=wall*2+3.4,anchor=BOT);
                up(wall*2+3.4) {
                    hull() {
                        zrot(146) pie_slice(r=33.501,h=5.5,ang=154.5,anchor=BOT);
                        left(x) cyl(d=18,l=5.5,anchor=BOT);
                    }
                    tag("remove") left(34.2) back(31.5) zrot(-108) pie_slice(d=30,l=8,ang=45,anchor=BOT);
                    spur_gear(mod=1,teeth=65,thickness=5.5,anchor=BOT,spin=55.53,hide=27);
                }
            }
            tag("remove") position("horn_mount") {
                zrot_copies(n=4) right(6) {
                    up(ep) cyl(d=2+$slop*2,l=5.5+ep*2,anchor=TOP);
                    up(ep) cyl(d=4+$slop*2,l=horn_recess+ep,anchor=TOP);
                }
            }
            tag("remove") position("tie_bolts") xcopies(20) {
                up(ep) cyl(d=4+$slop*2,l=h+ep*2,anchor=TOP);
                up(ep) cyl(d=7.6+$slop*2,l=6+ep,anchor=TOP);
            }
        }
        children();
    }
}

module l2_cap(anchor,orient,spin) {
    x=60;
    zz=_6007ZZ[2]/2;
    h=zz+$slop/2+wall*2+3.4+5.5;
    anchors=[
        named_anchor("idler_mount",[x,0,h]),
        named_anchor("tie_bolts",[0,0,h])
    ];
    attachable(anchor,orient,spin,anchors=anchors) {
        color("#ddd") diff() {
            cyl(d=_6007ZZ[0]-$slop,l=zz+$slop/2,anchor=BOT);
            up(zz+$slop/2) {
                cyl(d=_6007ZZ[0]+16,l=wall*2+3.4,anchor=BOT);
                up(wall*2+3.4) {
                    hull() {
                        cyl(r=33.501,h=5.5,anchor=BOT);
                        right(x) cyl(d=18,l=5.5,anchor=BOT);
                    }
                }
            }
            tag("remove") position("idler_mount") {
                zrot_copies(n=4) right(6) {
                    up(ep) cyl(d=2+$slop*2,l=5.5+ep*2,anchor=TOP);
                    up(ep) cyl(d=4+$slop*2,l=horn_recess+ep,anchor=TOP);
                }
            }
            tag("remove") position("tie_bolts") xcopies(20) {
                up(ep) cyl(d=4+$slop*2,l=h+ep*2,anchor=TOP);
                up(ep) nut_trap_inline(8+ep,"M4",anchor=TOP);
            }
        }
        children();
    }
}

module l3(anchor,orient,spin,l=0) {
    anchors=[
        named_anchor("motor",rot=right(7.5)*up(26+wall*2+l)),
        named_anchor("motor_mount",[-15,0,-10]),
        named_anchor("upper_motor_mount",[0,0,wall])
    ];
    attachable(anchor,orient,spin,anchors=anchors) {
        color("#6ba") diff() {
            up(wall*2+l) cuboid([34+wall*2,23+wall*2,wall*2+20+l],chamfer=wall,edges=[TOP],anchor=TOP);
            tag("remove") {
                up($slop) cuboid([34+$slop*2,23+$slop*2,20+$slop*2],anchor=TOP);
                down(10) right(7.5) {
                    ycyl(d=18,l=29);
                    yrot(40) cuboid([18,29,28],anchor=TOP);
                }
                position("motor_mount") zcopies(16) {
                    ycyl(d=2+$slop*2,l=23+wall*2+ep*2);
                    yflip_copy() back(23/2+wall+ep)
                        ycyl(d=4+$slop*2,l=motor_recess+ep,anchor=BACK);
                }
                position("upper_motor_mount") grid_copies([30,16],n=2) {
                    down(wall-$slop+ep) cyl(d=2+$slop*2,l=wall*2+l-$slop+ep*2,anchor=BOT);
                    cyl(d=4+$slop*2,l=wall-$slop+ep,anchor=TOP);
                }
            }
        }
        children();
    }
}

mod=1.028;
t1=12;
t2=12;
t3=12;
face_width=4;
grip_teeth=20;
grip_mod=15/grip_teeth; // Equal gears on the 15 mm horn-to-screw spacing.

// shaft_l sets the two 9 mm shafts; servo_mount_l sets the upper 11 mm servo mount.
module wrist(anchor,orient,spin,shaft_l=28,servo_mount_l=10) {
    // Opposite motor turns bend the wrist; matching turns twist it.
    drive_a=(t2*pose[4]+t3*pose[5])/t1;
    drive_b=(-t2*pose[4]+t3*pose[5])/t1;
    attachable(anchor,orient,spin) {
        zrot(45) l4() {
            // Install before the two wrist motors; 3 mm engagement in the horn.
            position("horn_mount") zrot(-45) zrot_copies(n=4) right(6)
                color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                    atype="head",anchor=BOT);
            position("wrist") {
                zrot(-45) up(shaft_l+33.14+$slop) {
                    xrot(-pose[4]) wrist_pin2() {
                        %color_this("#888") screw("M3,16",head="socket",atype="head",drive="hex",orient=TOP)
                            attach(BOT) up(9.88) m3_nyloc_nut(anchor=BOT);
                    }
                    xflip_copy() wrist_pin3();
                }
                right(2.6) fwd($slop/2) xl330(spin=270,drive=drive_a,anchor=BOT+LEFT)
                    position("horn") up($slop) wrist_pin(shaft_l,drive=drive_a) {
                        wrist_pivot(bend=pose[4]) {
                            wrist2(servo_mount_l,phase=pose[4]*t2/t3) {
                                xl330(spin=90,drive=pose[6],horn=false,idler_disk=true)
                                    attach("horn") gripper_jaw(horn=true,anchor="horn") {
                                        position("screw") color("#888") down(4.9)
                                            import("../corvid/xl330/part_10.stl",convexity=10);
                                        // M2x6 tapping screws, with 3 mm engagement in the idler disk.
                                        position("idler_screws") zrot_copies(n=4) right(6)
                                            color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                                                atype="head",anchor=BOT,orient=DOWN);
                                    }
                                color("#888") screw("M2",l=8,head="pan",drive="phillips",thread=false,
                                    atype="head",anchor=BOT,orient=RIGHT);
                                color_this("#888") screw("M3",l=grip_bolt_l,head="socket",drive="hex",thread=false,
                                    atype="head",anchor=BOT,orient=RIGHT)
                                    position(BOT) down(jaw_t+1.5+$slop-ep-grip_nut_recess)
                                        m3_nyloc_nut(thread=false,anchor=BOT,spin=30-pose[6],orient=DOWN);
                                gripper_jaw(spin=-pose[6],orient=LEFT);
                            }
                        }
                        %color_this("#888") screw("M3,16",head="socket",atype="head",drive="hex",anchor=BOT,orient=DOWN)
                            attach(BOT) up(9.69) m3_nyloc_nut(anchor=BOT,spin=-15);
                        zrot_copies(n=4) right(6)
                            color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                                atype="head",anchor=BOT);
                    }
                left(2.6) back($slop/2) xl330(spin=90,drive=drive_b,anchor=BOT+LEFT)
                    position("horn") up($slop) wrist_pin(shaft_l,drive=drive_b) {
                        wrist_pivot();
                        %color_this("#888") screw("M3,16",head="socket",atype="head",drive="hex",anchor=BOT,orient=DOWN)
                            attach(BOT) up(9.69) m3_nyloc_nut(anchor=BOT,spin=-15);
                        zrot_copies(n=4) right(6)
                            color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                                atype="head",anchor=BOT);
                    }
            }
        }
        children();
    }
}

module wrist_pin2() {
    tag_scope("wrist_pin2") color_this("#ccc") diff() {
        xcyl(d=5-$slop,l=14.3-$slop);
        xcyl(d=5.5,l=8,chamfer=0.5);
        down(2.75) cyl(d=5.5,h=6.6-$slop,anchor=BOT); // flat seat below the cross-shaft
        down(3) screw_hole("M3",l=16,head="socket",atype="head",orient=BOT,anchor=BOT,$slop=0.1);
    }
    up(8.63) children(0); // screw
}

module wrist_pin3() {
    color_this("#ccc") diff() right(7.15+$slop/2) {
        x=3.406;
        xcyl(d=5-$slop,l=x,anchor=LEFT);
        right(x) {
            xcyl(d=7.5-$slop*2,h=7.25,chamfer=0.7+$slop,anchor=LEFT);
            right(7.25/2) cyl(d=5.5,h=3.75-$slop,anchor=BOT); // flat nyloc seat
            up(3.55+$slop) right(7.25/2) screw_hole("M3",l=16,head="socket",atype="head",orient=TOP,anchor=BOT,$slop=0.1);
        }
    }
}

// The flange reaches the horn at -$slop, preserving the gear height.
module wrist_pin(shaft_l=28,drive=0) {
    head_r=2+$slop;
    diff() {
        color_this("#ccc") down($slop) cyl(d=18,h=3,anchor=BOT);
        color_this("#ccc") up(wall/2) cyl(d=5.8,h=shaft_l+wall+0.4,anchor=BOT);
        color_this("#ccc") cyl(d=9,h=shaft_l,chamfer2=-0.8,anchor=BOT)
        attach(TOP) color_this("#ccc") gear_spin(drive)
            bevel_gear(mod=mod,teeth=t1,mate_teeth=t2,anchor=BOT,spiral=0,cutter_radius=0,face_width=face_width) {
                attach_gear(45+180) children(0); // wrist_pivot
                attach(BOT,BOT) down(1)
                    screw_hole("M3",l=16,head="socket",atype="head",anchor=BOT,$slop=0.1,counterbore=shaft_l+wall);
            }
        tag("remove") zrot(drive) zrot_copies(n=4) right(6) {
            down($slop+ep) cyl(d=2+$slop*2,h=3+ep*2,anchor=BOT);
            up(3-$slop+ep) zscale(2)
                cyl(r=head_r,h=0.9+head_r,rounding2=head_r,anchor=BOT);
        }
    }
    up(shaft_l+1) children(1); // stationary pivot bolt
    zrot(drive) up(3-$slop) children(2); // horn screws
}
// !up($slop) wrist_pin(9); // print

module wrist_pivot(bend=0) {
    tag_scope() diff() {
        color_this("#6ba") bevel_gear(mod=mod,teeth=t2,mate_teeth=t1,spiral=0,cutter_radius=0,face_width=face_width)
        attach(BOT,BOT) color_this("#6ba") bevel_gear(mod=mod,teeth=t2,mate_teeth=t3,spiral=0,cutter_radius=0,face_width=face_width)
        attach_gear(90+bend) {
            tag("remove") cyl(d=5,h=11);
            children();
        }
    }
}

module wrist2(servo_mount_l=10,phase=0) {
    face_width=4;
    color_this("#6ba") tag_scope() diff() {
        bevel_gear(mod=mod,teeth=t3,mate_teeth=t2,spiral=0,cutter_radius=0,face_width=face_width)
            // Follow the tooth phase introduced by the changing mesh angle.
            zrot(phase) attach(BOT) color_this("#6ba") cyl(d=11,h=servo_mount_l,anchor=BOT) {
                attach(TOP,BOT) down(servo_mount_l)
                    screw_hole("M3",l=16,head="socket",atype="head",anchor=BOT,$slop=0.1,counterbore=servo_mount_l+0.2);
                position(TOP) wrist_bracket() {
                    tag("keep") children(2); // M3 bracket screws
                    tag("keep") children(3); // gripper jaw
                }
                attach(TOP,LEFT) up($slop) children(0); // servo
                position(TOP) up(2+$slop) xflip_copy() ycopies(30)
                    right(23/2+$slop+wall-motor_recess) tag("keep") children(1); // bracket screws
            }
    }
}
// !wrist2(6); // print

// U-bracket for the gripper motor, printed as part of wrist2.
// Seat at the origin, flush with the shaft end; arms on ±X at the lower pair of 30 mm-spaced holes.
module wrist_bracket() {
    x=23/2+$slop;
    z2=wall*2;
    z=x+z2+ep;
    tag_scope()
    color_this("#6ba") difference() {
        union() {
            cuboid([(z-ep)*2,34,wall],chamfer=2,edges="Z",anchor=TOP);
            xflip_copy() right(x)
                cuboid([z2,34,20],chamfer=1,edges=[TOP+FWD,TOP+BACK,BACK+RIGHT,FWD+RIGHT],anchor=LEFT+BOT);
            down(wall) cyl(d1=11,d2=19,h=wall,anchor=TOP);
        }
        xflip_copy() fwd(7.5) up(10+$slop) left(z-1) screw_hole("M3",l=grip_bolt_l,head="socket",atype="head",orient=RIGHT,anchor=BOT,$slop=0.1);
        back(7.5) up(10+$slop) {
            xcyl(d=10,h=z,anchor=RIGHT);
        }
        back(7.5) up(10+$slop) {
            s=16+$slop*2;
            xcyl(d=s,h=z,anchor=LEFT);
            right(14.5-$slop) xcyl(d=16+$slop*2,h=z-14.5+$slop+ep,anchor=LEFT); // idler jaw flange
            xrot(-45) cuboid([z,s,s],chamfer=-13,edges=[TOP+FWD,TOP+BACK],anchor=LEFT+BOT);
        }
        // Side access to the lower jack, through the floor toward the bevel gear.
        right(9) fwd(1.5) up(1+ep)
            cuboid([6.2+$slop*2,10.4+$slop*2,wall*3+ep*2],anchor=TOP+LEFT);
        up(2+$slop) xflip_copy() yflip_copy() fwd(15) {
            right(x-ep) xcyl(d=2+$slop*2,h=wall+ep*2,anchor=LEFT);
            right(z) {
                d=4+$slop*2;
                h=z2-wall+motor_recess+ep;
                xcyl(d=d,h=h,anchor=RIGHT);
                cuboid([h,d,d],anchor=RIGHT+BACK);
            }
        }
    }
    xflip_copy() fwd(7.5) up(10+$slop) left(z-1) children(0);
    left(z-ep+$slop) fwd(7.5) up(10+$slop) children(1);
}

// -5..130 degrees needs ten horn teeth and nine pivot teeth, including entry and exit contact.
// Tooth centres: -234..-72 on the horn jaw, 81..225 on the pivot jaw after its spin.
module gripper_teeth(horn=false) {
    cyl(r=root_radius(mod=grip_mod,teeth=grip_teeth,profile_shift=0,backlash=0.1),h=jaw_t,anchor=BOT);
    spur_gear(mod=grip_mod,teeth=grip_teeth,thickness=jaw_t,hide=grip_teeth-(horn?10:9),
        gear_spin=horn?-162:-54,profile_shift=0,backlash=0.1,anchor=BOT);
}

// Replaces the stock horn, like base_motor_gear(); the gear stays gap above the horn face.
module gripper_horn_gear(anchor="horn",spin=0,orient=UP) {
    gap=wall*2+$slop*2-2.5;
    anchors=[
        named_anchor("horn",[0,0,0],DOWN),
        named_anchor("screw",[0,0,-1.65])
    ];
    attachable(anchor,spin,orient,d=15,l=gap+jaw_t,cp=[0,0,(gap+jaw_t)/2],anchors=anchors) {
        color("#ddd") difference() {
            union() {
                horn_insert();
                cyl(d=9.7,h=gap+ep,anchor=BOT);
                up(gap) gripper_teeth(horn=true);
            }
            horn_insert_neg();
        }
        children();
    }
}
// !xrot(180) gripper_horn_gear(anchor=TOP);

module gripper_pivot_gear(anchor=BOT,spin=0,orient=UP) {
    attachable(anchor,spin,orient,d=15,l=jaw_t+0.5,cp=[0,0,(jaw_t-0.5)/2]) {
        color("#ddd") difference() {
            union() {
                gripper_teeth();
                down(0.5) tube(or=6,ir=6-1.5,h=0.5,chamfer1=0.5,anchor=BOT);
            }
            down(ep) cyl(d=3+$slop*2,h=jaw_t+ep*2,anchor=BOT);
        }
        children();
    }
}
// !gripper_pivot_gear();

// Upper pivot at the origin, fingers along +X; horn=true mounts the other jaw to the servo and idler.
module gripper_jaw(horn=false,anchor="pivot",spin=0,orient=UP) {
    span=23+wall*4+$slop*4;
    gap=wall*2+$slop*2-2.5;
    arm_w=wall*2;
    root_l=sqrt(10*10+9.5*9.5)+$slop+arm_w/2; // Motor corner sweep plus clearance.
    tip_y=(15-arm_w)/2*(horn?-1:1);
    r=horn?9:grip_mod*(grip_teeth+2)/2;
    size=[finger_l+pad/2+r,r*2,span+2*jaw_t+1];
    anchors=[
        named_anchor("pivot",[0,0,0]),
        if (horn) named_anchor("horn",[0,0,0.5-gap],DOWN),
        if (horn) named_anchor("screw",[0,0,0.5-gap-1.65]),
        if (horn) named_anchor("idler_screws",[0,0,-span+gap-3.5],DOWN)
    ];
    attachable(anchor,spin,orient,size=size,cp=[(finger_l+pad/2-r)/2,0,-span/2],anchors=anchors) {
        color("#ddd") difference() {
            union() {
                if (horn) {
                    down(gap-0.5) gripper_horn_gear();
                    down(span+jaw_t+0.5) cyl(d=16,h=gap+jaw_t,anchor=BOT);
                } else {
                    gripper_pivot_gear(spin=180+180/grip_teeth);
                    down(span) xrot(180) {
                        up(0.5) cyl(d=12-$slop*2,h=jaw_t,anchor=BOT);
                        tube(or=6-$slop,ir=4.5,h=0.5,chamfer1=0.5,anchor=BOT);
                    }
                }
                down(span/2) zflip_copy() up(span/2+0.5) right(root_l/2)
                    cuboid([root_l-arm_w,arm_w,jaw_t],anchor=BOT);
                right(root_l) down(span/2)
                    cuboid([arm_w,arm_w,span+2*jaw_t+1],rounding=arm_w-1,edges=[TOP+RIGHT,BOT+RIGHT]);
                down(span/2) hull() {
                    right(root_l) cuboid([arm_w,arm_w,span/2]);
                    right(finger_l) back(tip_y) {
                        ycyl(d=pad,h=arm_w);
                        cuboid([pad,arm_w,pad],anchor=RIGHT);
                    }
                }
            }
            if (horn) {
                down(gap-0.5) horn_insert_neg();
                down(span+jaw_t+0.5+ep) {
                    cyl(d=6+$slop*2,h=gap+jaw_t+ep*2,anchor=BOT);
                    zrot_copies(n=4) right(6) {
                        cyl(d=2+$slop*2,h=gap+jaw_t+ep*2,anchor=BOT);
                        // Leave 3 mm under the screw heads, regardless of jaw thickness.
                        cyl(d=4+$slop*2,h=gap+jaw_t-3+ep,anchor=BOT);
                        if ($idx>0) cuboid([4+$slop*2,4+$slop*2,gap+jaw_t-3+ep],anchor=BOT+LEFT);
                    }
                }
            } else down(span/2) zflip_copy() {
                up(span/2-ep) cyl(d=3+$slop*2,h=jaw_t+0.5+ep*2,anchor=BOT);
                up(span/2+jaw_t+0.5+ep)
                    cyl(d=(5.5+$slop*2)/cos(30),h=grip_nut_recess+ep,$fn=6,anchor=TOP);
            }
        }
        children();
    }
}
// !yrot(90) gripper_jaw(anchor=RIGHT); // print
// !yrot(90) gripper_jaw(horn=true,anchor=RIGHT); // print

finger_l=35; // pivot to pad centre
pad=5; // gripper pad diameter

module l4(anchor="horn",spin=0,orient=UP) {
    xy=20*2-0.6;
    floor_z=0.5-3*$slop;
    floor_h=4.8; recess=1.8;
    size=[xy,xy,24.5+$slop-floor_z+floor_h];
    anchors=[
        named_anchor("horn",[0,0,floor_z-floor_h],DOWN),
        named_anchor("horn_mount",[0,0,floor_z-recess]),
        named_anchor("wrist",[0,0,0])
    ];
    attachable(anchor,spin,orient,size=size,
        cp=[0,0,floor_z-floor_h+size.z/2],anchors=anchors) {
        color("#6ba") diff() {
            up(floor_z-floor_h) offset_sweep(
                rect([xy,xy],chamfer=[5-$slop/2,0,5-$slop/2,0]),
                height=size.z,bottom=os_chamfer(height=wall),anchor=BOT);
            tag("remove") zrot_copies(n=2) up(23+$slop) {
                fwd(10) right(2.5) cuboid([34+$slop*2,20+$slop*2,22.5+$slop*4],anchor=TOP);
                fwd(10+$slop/2) right(10+$slop/2) up(3) {
                    z=22.5+$slop*2+3;
                    cyl(d=18,l=z,anchor=TOP);
                    zrot(-45) cuboid([18,18,z],anchor=LEFT+TOP);
                }
            }
            tag("remove") position("horn_mount") zrot(-45) zrot_copies(n=4) right(6) {
                up(recess+ep) cyl(d=2+$slop*2,h=floor_h+ep*2,anchor=TOP);
                down(ep) cyl(d=4+$slop*2,h=recess+ep*2,anchor=BOT);
            }
            tag("remove") up(floor_z+ep) cyl(d=4.2+$slop*2,h=floor_h+ep*2,anchor=TOP);
        }
        children();
    }
}
// !l4(); // print

// xyview(angle=-55,xray=true) 
// zrot(-$t*360)
// xview(true,xray=false)

// Degrees: base,shoulder,elbow,forearm roll,wrist bend,wrist twist,jaws (-5–130).
// pose=[0,45,114,0,20,0,5];
pose=[0,45,45,0,0,0,0];

// pose=[30*sin($t*360),45+20*sin($t*360),45-20*sin($t*360),30*sin($t*360),20*sin($t*360),30*sin($t*360),62.5-67.5*cos($t*360)];
// Wrist showcase, a quarter of $t each: jaws, bend, twist, then all three together.
// sin^3 starts and stops each sweep at rest, so the quarters join without a jerk.
// q=floor($t*4); a=($t*4-q)*360;
// pose=[0,45,45,0,
//     q==1||q==3?30*sin(a)^3:0,
//     q==2||q==3?90*sin(a)^3:0,
//     q==0||q==3?65-65*cos(a):0];

// up(115) zview(true,xray=true) down(115)
// yview()
base(anchor=BOT) {
    attach(TOP) base_cap();
    attach(TOP,BOT) zrot(pose[0]) {
        up(11) xflip_copy() right(13) %color("#999") screw("M4,25",head="button",drive="hex",atype="head")
            attach(BOT) up(20.2) nut("M4",spin=60);
        l1_bushing();
        l1_bot();
        l1(pose) {
            // PHS M2x8 TAP; unthreaded envelopes for the bought screws.
            position("motor_mount") ycopies(16) xflip_copy() right(23/2+wall-motor_recess)
                color("#888") screw("M2",l=8,head="pan",drive="phillips",thread=false,
                    atype="head",anchor=BOT,orient=RIGHT);
            attach("motor") xl330(drive=-(65/28)*pose[1])
                attach("horn") l1_motor_gear()
                    position(TOP) down(horn_recess) zrot_copies(n=4) right(6)
                        color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                            atype="head",anchor=BOT);
            attach("j1") ball_bearing("6007ZZ");
            attach("j1") l2() {
                position("tie_bolts") down(6) xcopies(20)
                    color("#888") screw("M4",l=30,head="button",drive="hex",thread=false,
                        atype="head",anchor=BOT);
                // PHS M2x6 TAP into the horn and idler; 3 mm engagement.
                position("horn_mount") down(horn_recess) zrot_copies(n=4) right(6)
                    color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                        atype="head",anchor=BOT);
                attach(BOT,BOT) l2_cap() {
                    position("tie_bolts") down(8) xcopies(20)
                        color("#888") nut("M4",thread=false,anchor=BOT,spin=30);
                    position("idler_mount") down(horn_recess) zrot_copies(n=4) right(6)
                        color("#888") screw("M2",l=6,head="pan",drive="phillips",thread=false,
                            atype="head",anchor=BOT);
                }
                attach("motor") xl330(spin=pose[2],drive=-pose[2],idler_disk=true)
                    attach(RIGHT,BOT) l3() {
                        position("motor_mount") zcopies(16) yflip_copy() back(23/2+wall-motor_recess)
                            color("#888") screw("M2",l=8,head="pan",drive="phillips",thread=false,
                                atype="head",anchor=BOT,orient=BACK);
                        // PHS M2x8 TAP, installed from inside the cradle before the lower motor.
                        position("upper_motor_mount") grid_copies([30,16],n=2)
                            color("#888") screw("M2",l=8,head="pan",drive="phillips",thread=false,
                                atype="head",anchor=BOT,orient=DOWN);
                        attach("motor") xl330(spin=270,drive=pose[3])
                        attach("horn") wrist(shaft_l=12+$slop,servo_mount_l=6); // clears pivot screw tips
                    }
            }
        }
    }
    attach(TOP,BOT) down(_6007ZZ[2]) ball_bearing("6007ZZ");
    attach("motor",TOP) xl330(orient=TOP,anchor=BOT,spin=90,simple=true,
        horn=false,drive=-(73/14)*pose[0])
        attach("horn") base_motor_gear()
            // Original retaining screw; its head underside is Z=4.9 in the source mesh.
            position("screw") color("#888") down(4.9)
                import("../corvid/xl330/part_10.stl",convexity=10);
}
as5600(pins=false,anchor=BOT);

echo(str("\n",
    "sh ./do_mp4.sh arm00.scad ",
    $vpt[0],",",$vpt[1],",",$vpt[2],",",
    $vpr[0],",",$vpr[1],",",$vpr[2],",",
    $vpd,
    "\n"));
