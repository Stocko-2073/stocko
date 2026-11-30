include <BOSL2/std.scad>
include <BOSL2/nurbs.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;$slop=0.2;

// Chin-to-crown height in mm with cranial_height at 1
head_height=100;       // [60:1:160]
// Overall width scale of the head and bust
head_width=1;          // [0.86:0.01:1.16]
// Skull width above the temples, relative to the current head width
cranial_width=0.95;       // [0.86:0.01:1.20]
// Height from the widest ring of the reference skull to the crown
cranial_height=0.9;      // [0.75:0.01:1.30]
// Front-to-back scale of the head and bust
cranial_depth=1;       // [0.86:0.01:1.14]
// Chin-to-eye distance relative to Head 4
face_length=1;         // [0.76:0.01:1.20]
// Higher values draw in the jaw and narrow the chin
jaw_taper=-0.3;           // [-1:0.05:1]
// Profile angle offset in degrees. Positive raises the rear jaw below the ear.
jaw_sweep=3;           // [-10:1:10]
// Bend of the jaw edge in profile. At 0 it rises near the chin, at 1 it stays low until near the ear.
jaw_curve=0.5;           // [0:0.05:1]
// Soft tissue between the chin and throat. Higher values fill the hollow under the jaw.
under_chin_fullness=0; // [-1:0.05:1]
// Forward reach of the chin at 100 mm head height (mm)
chin_projection=0;    // [-3:0.25:3]
// Higher values widen the cheekbones
cheek_fullness=0;      // [-1:0.05:1]
// Neck breadth below the jaw at fixed shoulder width
neck_width=1;          // [0.80:0.01:1.15]
// Overall eye scale, including globe and lids
eye_size=1;            // [0.78:0.02:1.30]
// Iris diameter at the chosen eye width
iris_size=1;           // [0.70:0.05:1.25]
// Depth of the globe in its orbit at 100 mm head height (mm)
eye_setback=0;         // [-1.0:0.1:1.2]
eye_spacing=1;         // [0.87:0.01:1.13]
// Aperture height at a given eye size
eye_opening=1;         // [0.62:0.02:1.26]
// Outer corner angle in frontal view (degrees)
eye_tilt=17;           // [-10:1:25]
// Fullness of the lid where it rolls over the eye
lid_fullness=1;        // [0.65:0.05:1.35]
// Forward reach of the nose tip
nose_projection=1;     // [0.55:0.05:1.50]
// Prominence of the bridge at the chosen nose projection
nose_bridge=1;         // [0.65:0.05:1.35]
// Roundness of the nose tip in profile and across its width. 1 keeps the reference tip.
nose_tip_roundness=1;  // [0.50:0.05:1.75]
// Depth of the hollows under the nose wings. 0 leaves the wings smooth.
nostril_depth=0;       // [0:0.05:1.50]
// Nose-to-upper-lip distance. Higher values lower the mouth.
philtrum_length=1;     // [0.70:0.05:1.35]
// Definition of the groove and its two ridges above the upper lip. 0 gives a smooth muzzle.
philtrum_depth=1;      // [0:0.05:1.50]
mouth_width=1;         // [0.75:0.05:1.50]
// Vertical scale of both lips around the mouth opening.
mouth_height=0.7;        // [0.25:0.05:1.50]
// Fullness of the lips. Higher settings round and thicken both lips around the mouth opening.
lip_fullness=0.3;        // [0.20:0.05:1.40]
// Vertical separation of the lips at the center at 100 mm head height (mm)
mouth_opening=1;       // [0:0.25:2.5]
// Height of the mouth corners relative to the middle at 100 mm scale
mouth_curve=0.25;      // [-1.5:0.25:2.5]
// Outer ear silhouette and rim
ear_outline="classic"; // [classic,round,angular,pointed,folded]
// Raised folds inside the ear bowl
ear_folds="forked";    // [forked,hook,notch,plain]
ear_size=1;            // [0.80:0.01:1.25]
// Angle from the original ear position in degrees. Negative tucks the ears in, positive flares them out.
ear_angle=-10;           // [-20:1:30]
// Depth of the ear bowl and height of its inner folds. 0 gives a plain outer ear.
ear_relief=0.5;          // [0:0.05:1.50]
// Earlobe shape. -1 blends into the cheek, 0 keeps the original, and 1 gives a rounded free lobe.
earlobe_shape=1;       // [-1:0.05:1]
// Shift the ears up or down relative to the eyes at 100 mm head height (mm)
ear_height=0;          // [-4:0.25:4]

eye_x=16.24*eye_spacing;
eye_z=39.16*face_length;
eye_w=15.6*eye_size;
eye_h=8.8*eye_size*eye_opening;
// Reference distance from the base of the septum to the upper lip crest.
philtrum_span=(22.6-13.8)*face_length-0.14-mouth_opening/2-1.6*mouth_height;
lip_z=13.8*face_length+(1-philtrum_length)*philtrum_span;
lip_w=12*mouth_width;
lip_rounding=ease((lip_fullness-0.45)/0.95);
vault_z=60*face_length;
vault_radius=35.6*cranial_width;
crown_z=vault_z+(100-vault_z)*cranial_height;

// Each station gives Z, half-width, foremost Y, Y at widest point and hindmost Y.
// The receding jaw underside and the occiput have different slopes in profile.
levels=[
    [0,0.1,-29.58,-29.48,-29.38],
    [0.10,1.30,-31.60,-29.46,-29.05],
    [0.35,2.57,-32.29,-29.35,-27.91],
    [0.75,3.90,-32.82,-29.17,-26.45],
    [1.50,5.63,-33.45,-28.80,-24.10],
    [3.3,9.05,-34.4,-27.6,-17.7],
    [8,16.5,-36.1,-23.0,-2.0],
    [14,22.8,-37.6,-15.4,16.7],
    [20,26.6,-38.35,-9.1,28.2],
    [25,28.6,-38.05,-4.7,32.5],
    [32,29.9,-36.35,-1.7,36.8],
    [38,30.7,-35.55,0.6,40.5],
    [45,32.5,-37.1,1.6,42.9],
    [52,34.5,-39.5,3.2,44.0],
    [60,35.6,-39.8,3.35,44.4]
];

// Monotone cubic interpolation keeps a wide cheek or pointed chin from
// overshooting its silhouette. The tangent vanishes where a profile turns.
function contour_slope(a,b,c,k)=let(
    l=(b[k]-a[k])/(b[0]-a[0]),r=(c[k]-b[k])/(c[0]-b[0]))
    l*r<=0 ? 0 : 2*l*r/(l+r);
function contour(table,z)=let(
    i=constrain(len([for (p=table) if (p[0]<=z) 1])-1,0,len(table)-2),
    b=table[i],c=table[i+1],dz=c[0]-b[0],t=constrain((z-b[0])/dz,0,1))
    [for (k=[1:len(b)-1]) let(
        l=i==0 ? (c[k]-b[k])/dz : contour_slope(table[i-1],b,c,k),
        r=i+2==len(table) ? 0 : contour_slope(b,c,table[i+2],k))
        lerp(b[k],c[k],t*t*(3-2*t))+dz*t*(1-t)*((1-t)*l-t*r)];

// The two half ellipses meet at the side meridian. Their independent depths
// put the widest part of the jaw farther forward than the widest part of the vault.
face_levels=[for (p=levels) let(z=p[0],chin=chin_projection*(1-ease(z/17)),
    jaw=4.5*(1-exp(-z/4))*bump((z-12)/12.7)*(1-ease((z-26)/10)),
    cheek=2.65*bump((z-28)/15)*ease(z/12)*(1-ease((z-41)/17)))
    [z,p[1]-jaw_taper*jaw+cheek_fullness*cheek,p[2]-chin,p[3]-chin,p[4]-chin]];
// The rear jaw guide sits 20 mm above the chin, directly below the ear.
// Measure its angle in profile after applying face length and cranial depth.
ear_yz=[6.8,35*face_length+ear_height];
jaw_run=(ear_yz.x-face_levels[0][3])*cranial_depth;
jaw_angle=atan2(20*face_length,jaw_run);
rear_jaw_h=jaw_sweep==0?20:jaw_run*tan(jaw_angle+jaw_sweep)/face_length;
function mandible_h(h)=let(weight=h<rear_jaw_h ? ease(h/rear_jaw_h) :
    1-ease((h-rear_jaw_h)/(48-rear_jaw_h))) h+(20-rear_jaw_h)*weight;

function skull_guide(h)=h<60 ? let(s=contour(face_levels,h))
    [s[0]*lerp(1,cranial_width,ease((h-40)/20)),s[1],s[2],s[3]] :
    let(t=constrain((h*face_length-vault_z)/(crown_z-vault_z),0,1),z=60+40*t)
    [vault_radius*sqrt(1-t*t),3.35-43.43*sqrt(1-pow((z-55)/45,2)),3.35,
        3.35+41.06*sqrt(1-pow((z-59)/41,2))];

// A cubic B-spline carries the temples and occiput across the widest ring.
// Its guides are spaced in height after applying the face and crown proportions.
skull_pitch=7;
skull_guides=[for (h=[0:skull_pitch:crown_z/face_length+2*skull_pitch]) skull_guide(h)];
function skull_section(h)=let(t=(h*face_length-vault_z)/(crown_z-vault_z),
    blend=ease((h-14)/14)*(1-ease((t-0.20)/0.32)),s=skull_guide(h))
    blend==0 ? s : let(q=h/skull_pitch,i=floor(q),u=q-i,v=1-u,
        weights=[v*v*v,4-6*u*u+3*u*u*u,4-6*v*v+3*v*v*v,u*u*u]/6,
        scalp=lerp(s,weights*select(skull_guides,i-1,i+2),blend),
        // The rear curve starts above the nape. The front keeps the cheek and socket guides up to the brow.
        face=lerp(s,scalp,ease((h-38)/14)))
    [face[0],face[1],face[2],scalp[3]];

// The side follows the jaw guide. The back shares half the change in depth
// to round the transition into the occiput.
function swept_section(h,swept)=let(s=skull_section(h),j=swept?mandible_h(h):h,
    side=j==h?s:skull_section(j)) [side[0],s[1],side[2],(s[3]+side[3])/2];
// A bowed jaw carries the breadth of a higher section down and back. The bend
// vanishes at both ends of the sweep, leaving the chin point and ear station fixed.
function head_section(h,swept=true)=let(s=swept_section(h,swept),u=h/rear_jaw_h)
    !swept || jaw_curve==0 || u<=0 || u>=1 ? s :
    let(bend=jaw_curve*u*(pow(1.008/(u+0.008),0.73)-1)*(1-u),
        side=swept_section(h+1.4*rear_jaw_h*bend,true),
        setback=0.4*(ear_yz.x-face_levels[0][3])*bend)
    [lerp(s[0],side[0],0.5),s[1],side[2]+setback,lerp(s[3],side[3],0.55)];
function forehead_round(z)=lookup(z,[[6,0],[14,0.03],[24,0.16],[34,0.19]]);
function bump(t)=exp(-t*t);
function muzzle(x,h)=1.80*bump(x/(lip_w*0.68))*bump((h-18.3)/7.7)+
    0.68*lip_rounding*bump(x/(lip_w*0.78))*bump((h*face_length-lip_z)/(3.3+3.6*mouth_height));
function face_arc(s,u,z)=let(x=abs(u*s[0]),
    orbit=0.85*bump((x-eye_x+6)/9)*bump((z-30)/6.8)
        +bump((x-eye_x+4)/8.3)*bump((z-47.5)/6)
        -0.75*bump((x-eye_x-8)/5.8)*bump((z-42)/5.8)
        -1.16*bump(x/7.6)*bump((z-44.2)/6.1)
        +0.64*bump((x-eye_x+3.8)/5.3)*bump((z-45.8)/4.8))
    s[2]-(s[2]-s[1])*sqrt(max(0,1-u*u))*(1+forehead_round(z)*u*u)
        +(orbit-muzzle(x,z)-1.25*cheek_fullness*bump((x-18)/8.5)*bump((z-25)/9))*pow(1-u*u,2);
function front_y(x,z)=let(h=z/face_length,s=head_section(h))
    face_arc(s,x/s[0],h);

// Roundness spreads the tip in height and width, fading smoothly into the bridge and philtrum.
function nose_tip_spread(h)=(nose_tip_roundness-1)*pow(max(0,1-pow((h-25.7)/9,2)),3);
// Guides give height and forward reach from the bare face. Spreading them vertically
// keeps their original Y coordinates, so projection still sets the reach of the spline.
nose_profile=nurbs_curve([for (p=[
    [15,0],[19,0.42],[22.6,2.8],[25.2,5.8],[26.2,6.15],[29.8,4.35*nose_bridge],
    [37,0.98*nose_bridge],[40.5,0.34*nose_bridge],[50,0],[56,0],[60,0]])
    [p.x+(p.x-25.7)*nose_tip_spread(p.x),
        front_y(0,p.x*face_length)-p.y*nose_projection]],3,splinesteps=24);
function nose_depth(s,h)=h<=15 || h>=60 ? 0 :
    (face_arc(s,0,h)-lookup(h,nose_profile))*ease((h-15)/4)*(1-ease((h-52)/8));

// The columns spread from the septum to Cupid's bow. The groove fades into the lip crest.
function philtrum(x,h)=let(t=(22.6-h)*face_length/(philtrum_span*philtrum_length+0.9*mouth_height))
    t<=0 || t>=1 || philtrum_depth==0 ? 0 :
    let(side=lerp(0.80,0.15*lip_w,ease(t)),w=0.73+0.18*ease(t))
    philtrum_depth*pow(sin(180*t),2)*(0.47*bump(x/side)-
        0.21*(bump((x-side)/w)+bump((x+side)/w)));

// A tapered hollow follows the underside of each ala. Its upper edge rolls forward.
function nostril_recess(x,h)=let(u=(abs(x)-2.15)/1.85)
    abs(u)>=1 || h<20 || h>25 || nostril_depth==0 ? 0 :
    let(v=h-22.35-0.5*u+0.42*u*u,
        hollow=pow(max(0,1-pow(v/(1.05+0.22*u),2)),3),
        rim=pow(max(0,1-pow((v-0.75)/0.78,2)),3))
    nostril_depth*sqrt(nose_projection)*pow(1-u*u,3)*(0.66*hollow-0.11*rim);

// Blend the wings toward their centerline depth under the rounded cap,
// keeping their relief on the flanks and a single apex at the tip.
function midface_arc(s,u,h,depth)=let(x=u*s[0],y=face_arc(s,u,h)+philtrum(x,h)) h<=15 || h>=60 ? y :
    let(spread=nose_tip_spread(h),rounded=constrain(spread/0.75,0,1),
        w=(2.1+1.5*ease((h-21)/5)+2.2*ease((h-27)/15)+4*ease((h-40)/15))*(1+0.65*spread),
        cap=exp(-pow(abs(x)/w,2.4-0.4*rounded)),
        wings=bump((x-2.9)/1.55)+bump((x+2.9)/1.55))
    y-depth*cap-1.45*nose_projection*bump((h-24.25)/1.55)*
        lerp(wings,2*bump(2.9/1.55),rounded*cap)+nostril_recess(x,h);
function midface_y(x,z)=let(h=z/face_length,s=head_section(h))
    midface_arc(s,x/s[0],h,nose_depth(s,h));

module oval(r) {
    scale(r/r.y) sphere(r=r.y);
}

// Connect corresponding points on each latitude and close the crown at one pole.
module head_blank() {
    sectors=2*ceil(180/max($fa,$fs*180/(PI*35.6)));
    lower=[for (i=[0:len(levels)-2]) let(h=levels[i][0],span=levels[i+1][0]-h,
        steps=jaw_curve>0 && h<1.5 ? max(4,ceil(span/0.15)) :
            ceil(span*face_length/$fs*(h>=20 && h<25?3:1)))
        each lerpn(h*face_length,(h+span)*face_length,steps,false)];
    dome=[for (a=lerpn(0,90,ceil(PI*max(vault_radius,crown_z-vault_z)/(2*$fs)),false))
        vault_z+(crown_z-vault_z)*sin(a)];
    zs=concat(lower,dome);
    // Extra meridians across the nose and lips resolve the narrow folds on the same skin.
    spokes=[for (j=[0:sectors-1]) let(steps=cos(360*(j+0.5)/sectors)>cos(12)?3:1)
        for (k=[0:steps-1]) let(a=360*(j+k/steps)/sectors) [sin(a),cos(a)]];
    n=len(spokes);
    rows=[for (z=zs) let(h=z/face_length,s=head_section(h),depth=nose_depth(s,h)) [for (p=spokes)
        [s[0]*p.x,p.y>=0?midface_arc(s,p.x,h,depth):s[2]-(s[3]-s[2])*p.y,z]]];
    pole=len(rows)*n;
    polyhedron(points=concat(flatten(rows),[[0,3.35,crown_z]]),faces=concat(
        [[for (j=[0:n-1]) j]],
        [for (i=[0:len(rows)-2],j=[0:n-1]) let(a=i*n+j,b=i*n+(j+1)%n)
            each [[a,a+n,b+n],[a,b+n,b]]],
        [for (j=[0:n-1]) [pole-n+j,pole,pole-n+(j+1)%n]]),convexity=10);
}

// The anterior neck turns under the chin before the posterior neck reaches
// the skull. A large ellipsoid trims the shoulder hem at the base.
neck_profile=[[-48,62,-28,5,38],[-42,56,-22,7.3,36.6],[-35,45.4,-16.2,9.4,35],
    [-25,29,-10.2,9.9,30],[-17,19.2,-9.2,8.3,25.7],[-9,15.2,-9.8,5.5,22.3],
    [-3,14.5,-11.1,3.8,20.8],[0,14.6,-12.2,3.9,20.5],[3.5,15,-15.2,4.0,20.75],
    [5,15.3,-17.1,4,20.9],[7,15.9,-22.5,4.4,21.3],[10,17.45,-28.5,4.2,22.05],
    [14,20.3,-31.0,3.3,23.8],[20,25.0,-32.0,0.5,27.4],[28,27,-32.0,0.5,31.5]];
// The upper neck follows a raised jaw. A lowered jaw can overlap its existing flare.
function neck_section(h)=let(j=min(h,mandible_h(h)),s=contour(neck_profile,j),
    nape=j==h?s[3]:contour(neck_profile,h)[3],
    jaw=jaw_taper*lookup(j,[[3,0],[11,1.6],[18,2.1],[26,1]]),
    blend=ease((j+40)/21)*(1-ease((j-6)/22)),
    hollow=max(0,s[1]-face_levels[0][3]),
    pad=under_chin_fullness*(under_chin_fullness<0?0.24:0.50)*hollow
        *ease((h+18)/19)*(1-ease((j-4)/10)))
    [(s[0]-jaw)*lerp(1,neck_width,blend),s[1]-pad,s[2],nape];
module neck(base_z) {
    hs=[for (h=[floor(base_z)-1:0.8:28.7+max(0,rear_jaw_h-20)]) h];
    rings=[for (h=hs) [neck_section(h),h>0?h*face_length:h]];
    intersection() {
        union() for (i=[0:len(rings)-2]) hull()
            for (j=[i,i+1]) let(s=rings[j][0])
                translate([0,s[2],rings[j][1]]) scale([1,1,j==i?1:-1])
                linear_extrude(height=ep,scale=0) union()
                for (side=[-1,1]) intersection() {
                    scale([s[0],side<0?s[2]-s[1]:s[3]-s[2]]/32) circle(r=32);
                    move([-65,side<0?-45:0]) square([130,45]);
                }
        up(-45.5+96-1.9) oval([96,154,96]);
        up(base_z) cuboid([180,100,155],anchor=BOT);
    }
}

// Roll a fillet around the intersection of the neck and mandible. Each radial
// cubic leaves the neck along its tangent and arrives tangent to the underside.
function neck_xy(a,h)=let(s=neck_section(h))
    [s[0]*sin(a),s[2]-(cos(a)>0?s[2]-s[1]:s[3]-s[2])*cos(a)];
function inside_jaw(p,h)=let(s=head_section(h),u=abs(p.x)/s[0])
    u<1 && p.y>=face_arc(s,u,h) && p.y<=s[2]+(s[3]-s[2])*sqrt(1-u*u);
function jaw_floor(p,lo=0,hi=44)=hi-lo<0.015 ? (lo+hi)/2 :
    let(h=(lo+hi)/2) inside_jaw(p,h)?jaw_floor(p,lo,h):jaw_floor(p,h,hi);
function neck_join(a,lo=0,hi=34)=hi-lo<0.015 ? (lo+hi)/2 :
    let(h=(lo+hi)/2) inside_jaw(neck_xy(a,h),h)?neck_join(a,lo,h):neck_join(a,h,hi);
function throat_fillet(a)=let(h=neck_join(a),dir=[sin(a),-cos(a)],
    // Narrow the blend beside a bowed jaw so the throat meets its steeper turn below the ear.
    w=(2.4+3.3*pow((1+cos(a))/2,1.5))*(1-0.70*jaw_curve*pow(abs(sin(a)),3)),
    pad=3.6*max(0,under_chin_fullness)*max(0,cos(a)),
    start=h-(w+pad),reach=w+pad*abs(sin(a)),end=neck_xy(a,h)+reach*dir,
    z=jaw_floor(end),near=jaw_floor(end-0.35*dir),
    p=[each neck_xy(a,start)-0.06*dir,start],
    q=[each end,z+0.08+0.04*jaw_curve],
    neck_tan=[each (neck_xy(a,start+0.2)-neck_xy(a,start-0.2))/0.4,1],
    jaw_tan=[each dir,(z-near)/0.35])
    [p,p+0.56*(w+pad)*neck_tan,q-0.56*reach*jaw_tan,q];
module throat() {
    sections=[for (a=[0:4:356]) [throat_fillet(a),max(0,cos(a))]];
    // The pad hangs lowest between its two attachments and fades towards the ears.
    rings=[for (t=lerpn(0,1,10)) [for (section=sections) let(p=bezier_points(section[0],t),
        sag=1.65*max(0,under_chin_fullness)*pow(section[1]*4*t*(1-t),2))
        [p.x,p.y,(p.z>0?p.z*face_length:p.z)-sag]]];
    skin(concat([[for (p=rings[0]) [p.x*0.45,4+(p.y-4)*0.45,p.z]]],rings,
        [[for (p=last(rings)) [p.x*0.75,4+(p.y-4)*0.75,34*face_length]]]),slices=0);
}

// Carry the same 2D profile between parallel planes. Each end specifies
// [height, lateral offset, depth offset, lateral scale, depth scale].
module tapered_span(a,b) {
    h=b[0]-a[0];
    translate([a[1],a[2],a[0]])
        multmatrix([[1,0,(b[1]-a[1])/h,0],[0,1,(b[2]-a[2])/h,0],
            [0,0,1,0],[0,0,0,1]])
        linear_extrude(height=h,slices=1,scale=[b[3]/a[3],b[4]/a[4]])
        scale([a[3],a[4]]) children();
}

// Two cubic spans on each lid preserve distinct inner and outer corners.
upper_arc=[[-0.5,-0.278],[-0.394,0.205],[-0.236,0.527],[-0.015,0.569],
    [0.160,0.606],[0.412,0.481],[0.5,0.278]];
lower_arc=[[-0.5,-0.278],[-0.355,-0.306],[-0.195,-0.442],[-0.035,-0.437],
    [0.238,-0.443],[0.493,-0.110],[0.5,0.278]];
function lid_pt(t,upper)=let(arc=upper?upper_arc:lower_arc,i=t<0.5?0:3,
    p=bezier_points(select(arc,i,i+3),2*t-i/3))
    [eye_x+p.x*eye_w,eye_z+(p.y-0.556*p.x)*eye_h+p.x*eye_w*tan(eye_tilt)*head_width];

// An oblique ellipsoid recedes sharply at the outer corner of the aperture.
eye_radii=eye_w*[1.58,1.53,2.24];
eye_cx=eye_x-1.025*eye_w;
eye_cz=eye_z+0.74*eye_size;
eye_cy=front_y(eye_x,eye_z)+1.65+eye_setback+eye_radii.y*sqrt(1-pow((eye_x-eye_cx)/eye_radii.x,2));
function globe_y(x,z)=eye_cy-0.315*(x-eye_x)-eye_radii.y*
    sqrt(max(0,1-pow((x-eye_cx)/eye_radii.x,2)-pow((z-eye_cz)/eye_radii.z,2)));
module globe() {
    translate([eye_x,eye_cy,eye_cz])
        multmatrix([[1,0,0,0],[-0.315,1,0,0],[0,0,1,0],[0,0,0,1]])
        left(eye_x-eye_cx) oval(eye_radii);
}
function ease(t)=let(v=constrain(t,0,1)) v*v*(3-2*v);

// The limbus seats on the globe. Inner sections tip towards the viewer,
// fading to the tangent of the globe at the rim.
iris_r=0.313*eye_w*iris_size;
iris_x=eye_x-0.25*eye_size;
iris_z=eye_z+0.82*eye_size;
function cornea_y(x,z,u)=globe_y(x,z)-0.18*(1-ease((u-0.94)/0.10))+
    (-0.31*(x-iris_x)+0.08*(z-iris_z))*(1-ease((u-0.2)/0.85));
function eye_surface(x,z)=let(u=norm([(x-iris_x)/iris_r,(z-iris_z)/(1.035*iris_r)]))
    cornea_y(x,z,u);

// Draw the orbital fold out from the wet margin to the cheek and brow.
// The upper fold is deeper towards the temple. The lower rim has a shorter roll.
lid_samples=concat([for (i=[0:31]) [i/32,true]],[for (i=[32:-1:1]) [i/32,false]]);
function orbit_xz(q,d)=let(t=q[0],sg=q[1]?1:-1,h=sin(180*t),side=-cos(180*t),
    rim=lid_pt(t,q[1]),dz=sg*h+0.14*side,
    room=side<0?rim.x-0.4:0.98*head_section((rim.y+7.2*dz)/face_length)[0]-rim.x)
    rim+d*[side*constrain(room/max(0.01,7.2*abs(side)),0.08,1),dz];
function orbit_point(q,d)=let(p=orbit_xz(q,d),rim=lid_pt(q[0],q[1]),
    across=sin(180*q[0]),upper=q[1]?sin(90*min(1,across/0.78)):0,turn=ease(q[0]),
    t=constrain(d/(3.65+across*(q[1]?2.8:1.55)),0,1),
    weight=pow(1-t,2)*(1+0.45*t),
    delta=p-rim,dx=rim.x-eye_x+0.62*eye_w,dz=rim.y-eye_cz,
    slope=0.96*(dx*delta.x+dz*delta.y)/sqrt(max(1,pow(1.32*eye_w,2)-dx*dx-dz*dz)),
    roll=lid_fullness*(0.31+upper*0.62+turn*(0.35+1.45*upper))*(1-exp(-d/0.20))*
        bump((d-0.50-upper*(0.30+0.48*turn))/(1.0+upper*0.73)),
    crease=upper*(0.24+0.47*turn)*bump((d-2.05-0.86*turn)/0.81),
    y=lerp(midface_y(p.x,p.y),eye_surface(rim.x,rim.y)+0.45*slope,weight))
    [p.x,y+(1-ease((t-0.58)/0.42))*(crease-roll),p.y];

module socket_cut() {
    samples=concat([for (i=[0:44]) [(i+0.5)/45,true]],[for (i=[44:-1:0]) [(i+0.5)/45,false]]);
    back(5) xrot(90) linear_extrude(height=78)
        offset(delta=ep) polygon([for (q=samples) orbit_xz(q,6.35)]);
}

module orbital_lids() {
    ds=[0,0.12,0.28,0.50,0.78,1.1,1.5,2.0,2.55,3.2,4.0,5.0,6.0,6.5,7.2];
    rings=[for (d=ds) [for (q=lid_samples) let(p=orbit_point(q,d))
        p+[0,0.24*ease((d-6.25)/0.95),0]]];
    // Sink both walls into the backing solid. The globe meets the return at the wet margin.
    skin(concat(rings,[[for (p=last(rings)) [p.x,7,p.z]],
        [for (p=rings[0]) [p.x,7,p.z]]]),slices=0,closed=true);
}

module iris_bore() {
    translate([iris_x,-30,iris_z]) scale([1,1,1.035]) ycyl(r=iris_r*1.055,h=48);
}
module iris() {
    us=[0.015,0.25,0.45,0.65,0.80,0.90,0.94,0.98,1.02,1.06,1.065];
    skin(concat([for (u=us) [for (a=[0:5:355]) let(x=iris_x+iris_r*u*cos(a),
        z=iris_z+iris_r*1.035*u*sin(a)) [x,cornea_y(x,z,u),z]]],
        [[for (a=[0:5:355]) [iris_x+iris_r*1.065*cos(a),0,iris_z+iris_r*1.035*1.065*sin(a)]]]),
        slices=0);
}
module fitted_eye() {
    intersection() {
        back(8) xrot(90) linear_extrude(height=78)
            offset(delta=0.12) polygon([for (q=lid_samples) lid_pt(q[0],q[1])]);
        union() {
            difference() {
                union() {
                    globe();
                    translate([eye_x,eye_cy,eye_cz]) cuboid([eye_w*2,45,eye_h*2.5],anchor=FWD);
                }
                iris_bore();
            }
            iris();
        }
    }
}

function lip_half_gap(t)=let(f=max(0,1-t*t)) mouth_opening*f*lerp(1,f,lip_rounding)/2;
function lip_line(t)=lip_z+0.14+mouth_curve*t*t-lerp(0.55,0.32,lip_rounding)*(1-bump(t/0.36));

// A sagittal lip section wraps over the muzzle. Its height and relief fade
// independently towards the corners, so a broad mouth can keep fine lips.
module lips() {
    section=[[-5.5,0],[-4.85,0.16],[-3.95,0.88],[-3.33,1.64],[-2.86,1.95],
        [-2.33,1.84],[-1.57,1.54],[-0.90,1.23],[-0.42,0.78],[0,0.29],
        [0.55,1.05],[1.55,1.54],[2.10,1.45],[2.85,0.97],[3.5,0.53],
        [4.2,0.22],[4.85,0.035],[5.25,0]];
    vs=[for (i=[0:len(section)-2]) each lerpn(section[i][0],section[i+1][0],3,false),
        last(section)[0]];
    // Keep the wet edge and crest on their original section. Spread only the descending
    // shoulder so the lip approaches the slope of the cheek and chin at its perimeter.
    profiles=[for (v=vs) let(s=abs(v),crest=v<0?1.78:1.35,edge=v<0?-section[0][0]:last(section)[0],
        shoulder=v<0?2.90:2.35,
        roll=s<crest ? sqrt(1-pow(1-s/crest,2)) : 1-ease((s-crest)/(edge-crest)))
        [v,contour(section,v)[0],roll*(v<0?1.38:0.88),ease((s-shoulder)/(edge-shoulder))]];
    // Tall lips on a short face have less room to expand towards the chin and nose.
    extra_height=lip_rounding*min(mouth_height,max(0,2*face_length-mouth_height));
    // Let the upper lip land below the nostrils as the nose-to-mouth distance shortens.
    top_height=mouth_height+0.42*extra_height;
    room=20.8*face_length-lip_line(0)-lip_half_gap(0);
    squeeze=max(0,1/room-1/(last(section)[0]*top_height+1.55));
    rings=[for (t=lerpn(-1.35,1.35,68)) let(x=t*lip_w/2,corner=constrain(t,-1,1),
        taper=1-0.62*corner*corner,gap=lip_half_gap(t),line=lip_line(corner),
        u=abs(t)/(1+0.08*ease((abs(t)-0.60)/0.65)),
        pad=pow(max(0,1-pow(u/1.10,2)),1.45)*lerp(0.60,1,ease((mouth_height-0.25)/0.45)),
        bow=bump((abs(t)-0.28)/0.20)-0.45*bump(t/0.17),
        upper_height=taper*(mouth_height+extra_height*(0.41+0.065*bow)),spread=1.55*taper,
        lower_height=taper*(mouth_height+0.37*extra_height),
        chin_room=line-gap+section[0][0]*lower_height-3.4*face_length,
        corner_inset=0.08*ease((abs(t)-1.18)/0.17),
        front=[for (p=profiles) let(v=p.x,shoulder=p[3],
            upper=v*upper_height+shoulder*spread+
                0.56*philtrum_depth*mouth_height*bow*ease(v/1.6)*(1-shoulder),
            z=v<0 ? line+v*lower_height-gap-shoulder*min(spread,max(0,chin_room)) :
                line+sign(v)*gap+upper/(1+squeeze*upper),
            fine=exp(-pow(u/(v<0?0.60:0.66),v<0?2.6:2.15))*(1-ease((abs(t)-1.1)/0.25)),
            depth=lip_fullness*lerp(p.y*fine,p.z*pad,lip_rounding)-0.04-corner_inset,
            y=midface_y(x,z)-depth*(v>0 && depth>0?lerp(1,ease(depth/0.25),shoulder):1))
            [x,y,z]])
        concat(front,[for (p=[last(front),front[0]]) [x,midface_y(x,p.z)+1.2,p.z]])];
    skin(rings,slices=0);
}

module mouth_gap() {
    section=concat([[-1,-8],[1,-8]],[for (a=[0:6:180]) [cos(a),sin(a)]]);
    skin([for (t=lerpn(-1,1,44)) let(x=t*lip_w/2,z=lip_line(t),f=1-t*t)
        [for (p=section) [x,midface_y(x,z)+p.y*max(ep,2.1*f),
            z+p.x*max(ep,lip_half_gap(t))]]],slices=0);
}

// Local +X is lateral, +Y runs to the back of the ear.
function ear_contour(shape,bowl=false)=ear_outline=="round" ?
    [for (a=[0:4:356]) let(lobe=shape*pow(max(0,-cos(a)),3))
        [0.7+8.6*sin(a)+0.5*lobe,8.6*cos(a)-1.4*lobe]] :
    let(
    base=[[3.3,-5.8],[0.1,-9.0],[-1.7,-11.5],[-4.8,-12.0],[-5.4,-9.0],[-6.2,-6.0]],
    tip=shape<0 ? [[2.4,-4.9],[-1.0,-6.5],[-3.2,-7.5],[-5.7,-8.6],[-5.9,-7.2],[-6.2,-5.1]]
                : [[4.2,-5.5],[3.7,-8.7],[3.2,-11.9],[1.0,-14.7],[-2.1,-13.9],[-8.0,-12.4]],
    lobe=[for (i=idx(base)) lerp(base[i],tip[i],abs(shape))],
    // Follow the upper rim from the front attachment over the crown to the lobe.
    upper=ear_outline=="angular" ? [[-5.6,7.6],[-5.5,10.3],[-3.9,10.4],
            [-3.6,10.4],[-1.4,10.6],[7.7,10.5],[8.0,9.6],[8.6,7.9]] :
        ear_outline=="pointed" && !bowl ? [[-3.2,8.0],[7.8,12.3],[13.0,18.6],
            [13.7,19.4],[14.2,19.7],[12.4,9.0],[10.3,4.6],[8.3,0.5]] :
        ear_outline=="pointed" ? [[-3.8,7.5],[5.2,10.0],[8.1,13.1],
            [8.5,13.6],[9.2,13.9],[9.4,7.6],[8.6,4.1],[7.8,0.8]] :
        ear_outline=="folded" ? [[-5.2,8.8],[-3.9,14.2],[-1.5,14.6],
            [0.2,14.7],[3.7,15.0],[5.9,11.3],[5.8,6.7],[5.7,2.2]] :
        [[-5.3,7.4],[-4.0,9.9],[-2.2,10.8],[0.4,10.9],[4.0,11.7],[8.0,8.5],[7.8,3.0],[7.6,-1.8]],
    controls=concat(list_tail(upper,3),lobe,[[-3.6,-2.7],[-4.2,0.2],[-5.6,3.5],[-6.7,5.2]],list_head(upper,3)))
    bezpath_curve(controls,splinesteps=ear_outline=="classic"?8:16,endpoint=false);
ear_shell=[[-5.2,0.78],[-2.4,0.92],[-0.5,0.99],[0.8,1.015],
    [1.55,1.00],[2.12,0.966],[2.53,0.918],[2.78,0.858],[2.87,0.78]];
ear_bowl=[[-0.03,0.025],[0.02,0.22],[0.13,0.34],[0.43,0.46],[0.9,0.54],
    [1.55,0.605],[2.14,0.66],[2.59,0.718],[2.83,0.78],[3.04,0.85],[6.2,0.93]];
ear_lip=last(ear_shell).x;
ear_bowl_path=ear_contour(earlobe_shape>0?0.35*earlobe_shape:earlobe_shape,true);

module ear_turn(path,outline) {
    multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
        for (i=[0:len(path)-2]) let(a=path[i],b=path[i+1])
            tapered_span([a.x,0,0,a.y,a.y],[b.x,0,0,b.y,b.y]) polygon(outline);
}

// Scale the bowl and folds together about the outer face of the ear rim.
module ear_detail() {
    if (ear_relief>0) right(ear_lip*(1-ear_relief)) xscale(ear_relief) children();
}

// The round rim fades into the cheek at the front. The folded rim rolls forward at the back.
function ear_surface(p,x)=ear_outline=="round" ?
    [x-1.7*ease((-p.x-3)/5)*bump(p.y/4.2),each p] : let(
    root=ease((x+5.2)/5),
    curl=ear_outline=="folded" ? root*bump((p.y-5.6-0.65*p.x)/8) : 0,
    tip=ear_outline=="pointed" ? ease((p.y-3)/13)*ease((p.x-1)/10) : 0,
    depth=lerp(x,1.7+0.28*x,tip)+6.1*curl*ease((p.x+2.3)/7.2))
    [depth,p.x-0.90*curl*depth,p.y];

module ear_cup() {
    outer=ear_contour(earlobe_shape);
    if (ear_outline=="classic") difference() {
        ear_turn(ear_shell,outer);
        ear_detail() ear_turn(ear_bowl,ear_bowl_path);
    } else {
        // Matched rings carry the outer rim inward to a smaller bowl above the lobe.
        back=[[-5.8,0.20],[-5.6,0.42],[-5.2,0.60],[-4.6,0.74],[-3.7,0.84]];
        rim=[for (s=concat(back,list_tail(ear_shell))) [for (i=idx(outer)) let(
            blend=ease((s.x-1.55)/(ear_lip-1.55)),
            p=s.y*lerp(outer[i],ear_bowl_path[i],blend))
            ear_surface(p,s.x)]];
        floor=[for (j=[7:-1:0]) let(s=ear_bowl[j],x=lerp(ear_lip,s.x,ear_relief))
            [for (v=ear_bowl_path) ear_surface(s.y*v,x)]];
        skin(concat(rim,floor),slices=0);
    }
}

// Turn the ends into the bowl wall before they can crest the outer rim.
function ear_fold_station(p,section)=let(
    r=p==[0,0] ? 0 : norm(p)/norm(last(polygon_line_intersection(ear_bowl_path,[[0,0],p],RAY)[0])),
    u=r<=0.52 ? r : 0.52+0.18*(1-exp(-(r-0.52)/0.18)),
    floor=lookup(u,section),x=lerp(ear_lip,floor,ear_relief),
    q=ear_surface(u==r?p:p*(u/r),x))
    // Undo the relief scale on the rim displacement before scaling the whole ridge.
    [floor-0.90+(q.x-x)/ear_relief,q.y,q.z];

module ear_ridge(path,width,rise) {
    original=ear_outline=="classic" && ear_folds=="forked";
    // Fit the pattern inside the cup. The folded rim covers its upper third.
    size=ear_outline=="round" ? [0.96,0.70] : ear_outline=="folded" ? [0.69,0.70] : [1,1];
    offset=ear_outline=="folded" ? [0.55,-1.95] : [0,0];
    section=[for (s=ear_bowl) [s.y,s.x]];
    stations=[for (p=bezpath_curve(path,splinesteps=original?5:10))
        original ? [0.02+2.65*ease((norm([p.x/7.4,p.y/10.8])-0.17)/0.62)-0.90,each p] :
        ear_fold_station(v_mul(size,p)+offset,section)];
    ear_detail() for (i=[0:len(stations)-2]) hull() for (j=[i,i+1]) let(
        t=j/(len(stations)-1),f=0.26+0.74*pow(sin(180*t),0.62))
        translate(stations[j])
            oval([0.94+rise*f,width*(0.54+0.46*f),width*(0.65+0.35*f)]);
}

module ear() {
    z=ear_yz.y;
    // Seat the lobe and the upper rim against the new slope of the side of the head.
    spread=10*ear_size;
    shift=[for (dz=[-spread,spread]) let(h=(z+dz)/face_length)
        head_section(h)[0]-head_section(h,false)[0]];
    lean=(shift[1]-shift[0])/(2*spread);
    x=head_section(z/face_length,false)[0]+0.80+mean(shift);
    // Keep the round rim upright and seat its front edge more shallowly.
    seat=ear_outline=="round" ? skew(sxy=0.34,sxz=0.20+lean) :
        skew(sxy=0.59,sxz=0.20+lean,syz=0.16);
    // Rotate about the tilted front attachment in finished head proportions.
    sized=scale([head_width,cranial_depth,1])*seat;
    turn=rot(a=-ear_angle,v=apply(sized,UP),cp=apply(sized,[0,-3.5,0]));
    pose=ear_angle==0?seat:scale([1/head_width,1/cranial_depth,1])*turn*sized;
    translate([x,ear_yz.x,z]) scale(ear_size) multmatrix(pose) union() {
        ear_cup();
        if (ear_relief>0 && ear_folds=="forked") {
            ear_ridge([[-3.9,-4.35],[-2.7,-4.25],[1.1,-3.4],[2.2,-1.4],
                [3.25,1.2],[0.1,4.0],[-4.6,4.7]],1.12,1.32);
            ear_ridge([[1.3,2.0],[0.55,4.1],[-0.8,6.25],[-1.7,7.2]],0.90,0.87);
            ear_ridge([[-4.1,-4.05],[-3.7,-2.8],[-3.75,-0.55],[-4.3,0.4]],0.98,0.77);
        } else if (ear_relief>0 && ear_folds=="hook") {
            ear_ridge([[-3.6,5.9],[-0.5,6.2],[3.7,4.3],[3.3,0.1],
                [3.0,-3.5],[-1.5,-5.1],[-2.1,-2.2],[-2.5,-0.5],[-1.3,0.4],[-0.3,0.0]],1.22,1.90);
        } else if (ear_relief>0 && ear_folds=="notch") {
            ear_ridge([[-3.8,2.2],[-3.1,2.0],[-0.7,0.8],[1.8,-0.7],
                [1.1,-0.9],[-2.8,-1.8],[-3.8,-2.5]],1.12,1.85);
        }
    }
}

// Front faces -Y. BOT is the flat base. bust=false ends the sculpt at the upper neck.
// Select a starting face from the OpenSCAD Customizer presets in anime_head.json.
module anime_head(bust=true,anchor=BOT,spin=0,orient=UP) {
    base_z=bust?-45.5:-4;
    s=head_height/100;
    proportions=s*[head_width,cranial_depth,1];
    w=max(bust?92.2:77,2*vault_radius);
    attachable(anchor,spin,orient,size=v_mul(proportions,[w,89,crown_z-base_z]),
        cp=v_mul(proportions,[0,0,(crown_z+base_z)/2])) {
        color("#dec9b9") scale(proportions) union() {
            difference() {
                union() {
                    head_blank();
                    neck(base_z);
                    throat();
                    lips();
                    xflip_copy() ear();
                }
                xflip_copy() socket_cut();
                if (mouth_opening>0) mouth_gap();
                if (!bust && (under_chin_fullness>0 || jaw_curve>0))
                    up(base_z) cuboid([180,100,40],anchor=TOP);
            }
            xflip_copy() {
                orbital_lids();
                fitted_eye();
            }
        }
        children();
    }
}
// !anime_head(); // print

// $vpr=[90,0,0];
// $vpt=[0,0,head_height*0.73];
// $vpd=head_height*4.6;
anime_head();
