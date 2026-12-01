// Included by anime_head.scad. Coordinates are in the head's 100 mm sculpt frame.
hair_scale=head_height/100*[head_width,cranial_depth,1];
hair_brow_z=max([for (p=lid_rim) p.y])+brow_height;
hair_nape_z=ear_yz.y-17*face_length;
hair_gather_z=hair_nape_z+gather_height;
hair_gather_y=head_section(hair_gather_z/face_length)[3]+5;
hair_single=fringe_style=="open" && sidelock_length==0 && back_style=="braid";
hair_steps=$preview?32:52;

// Close both ends with triangle fans. The lower cap edge can rise over the ears.
module hair_loft(rows) {
    n=len(rows[0]);
    hi=n*len(rows);
    polyhedron(points=concat(flatten(rows),[mean(rows[0]),mean(last(rows))]),faces=concat(
        [for (j=[0:n-1]) [hi,j,(j+1)%n]],
        [for (i=[0:len(rows)-2],j=[0:n-1]) let(a=i*n+j,b=i*n+(j+1)%n)
            each [[a,a+n,b+n],[a,b+n,b]]],
        [for (j=[0:n-1]) [hi+1,hi-n+(j+1)%n,hi-n+j]]),convexity=12);
}

// Move the part along the dome. Turning its meridians keeps the cap on a narrow or tall skull.
function hair_surface(angle,height,pad,lift)=let(
    v0=constrain((height-vault_z)/(crown_z-vault_z),0,1),u0=sqrt(1-v0*v0),
    pitch=7*v0*v0,roll=asin(part_offset)*v0*v0,
    x=u0*sin(angle),y=-u0*cos(angle)*cos(pitch)-v0*sin(pitch),
    up=-u0*cos(angle)*sin(pitch)+v0*cos(pitch),
    v=up*cos(roll)-x*sin(roll),a=atan2(x*cos(roll)+up*sin(roll),-y),
    z=v0>0?vault_z+(crown_z-vault_z)*v:height,
    s=head_section(z/face_length),u=sqrt(max(0,1-v*v)),c=cos(a),
    front=c>0?face_arc(s,sin(a),z/face_length):s[2]-(s[3]-s[2])*c)
    [(s[0]+pad*u)*sin(a),front-pad*u*c,z+v*lift];
function hair_hem(a)=let(bob=back_style=="half_up",ear_top=ear_yz.y+
    ear_size*(ear_outline=="pointed"?23:ear_outline=="folded"?18:14),
    forehead=hair_brow_z+(fringe_style=="open"?19:14),
    peak=(fringe_style=="curtains"?15:fringe_style=="open"?1:6)*bump((a-part_offset*30)/28),
    skirt=fringe_style=="curtains" || bob ? (bob?22:29)*bump((abs(a)-112)/23) : 0)
    peak+contour([[0,forehead+2],[27,forehead-1],[46,forehead-(fringe_style=="open"?8:3)],
        [65,ear_top-(fringe_style=="open"?0:4)],[80,ear_top-1],
        [93,ear_top+1],[105,ear_top-1],[120,ear_top-15],
        [146,hair_nape_z+(bob?-10:-2)],[180,hair_nape_z+(bob?-12:-1)]],abs(a))[0]-skirt
        +(bob?1.6*sin(13*a+23*sin(a))*ease((abs(a)-105)/34):0);

// Below the ears a bob or a curtain falls alongside the neck before turning inward.
function hair_drape(a,z)=(back_style!="half_up" && fringe_style!="curtains") || z>=ear_yz.y ? [0,0,0] : let(
    drape=hair_surface(a,ear_yz.y,3,0)-hair_surface(a,z,3,0),
    k=0.83*ease((ear_yz.y-z)/18)*ease((abs(a)-85)/31))
    k*[drape.x,drape.y,0];
// In stereographic projection, a line through the tie traces a circular lock from
// crown to gather. Let the bob's loose lower layer keep its downward direction.
function hair_flow(a,z)=let(
    lat=z>=vault_z?acos(constrain((z-vault_z)/(crown_z-vault_z),0,1)):
        90+(vault_z-z)*0.94/face_length,
    tie_lat=90+(vault_z-hair_gather_z)*0.94/face_length,
    pull=back_style=="half_up"?0.78*ease((z-hair_gather_z+6)/24):1,
    r=tan(max(0.1,lat)/2)/tan(tie_lat/2),
    flow=atan2(sin(a),cos(a)+pull*r))
    flow+4.8*sin(2*a+lat)*sin(lat)+1.9*sin(3*a-1.3*lat);
function hair_ripple(phase)=let(k=(1+cos(phase))/2)
    1.65*pow(k,0.55)-0.55*pow(1-k,4)+0.35*sin(phase);
function cap_surface(a,z)=let(bob=back_style=="half_up",back=ease((abs(a)-78)/66),
    flow=hair_flow(a,z),phase=13*flow+26*sin(3*flow)+12*sin(5*flow),
    fade=ease((crown_z-z)/4.2),bundle=ease((abs(abs(a)-180)+1.7*abs(z-hair_gather_z))/21),
    // Individual striations drift across a larger lock as it turns about the ear.
    striae=0.30*cos(3*phase+38*sin(2*a+z))+0.16*cos(5*phase+54*sin(a-2*z)),
    flute=fade*bundle*(0.76*hair_ripple(phase)+0.21*cos(2*phase+46)+striae),
    fullness=(bob?6.4:3.6)*back*ease((crown_z-z)/(crown_z-vault_z)))
    hair_surface(a,z,4.1+fullness+flute,crown_lift+flute)+hair_drape(a,z);
function cap_point(a,t)=let(z=lerp(crown_z,hair_hem(a),1-cos(90*t)),p=cap_surface(a,z),
    taper=ease((t-0.94)/0.06)*(1-ease((abs(a)-75)/52)))
    taper==0?p:lerp(p,hair_surface(a,z,0.75,1)+hair_drape(a,z),taper);

module hair_cap() {
    n=$preview?240:432;
    angles=[for (j=[0:n-1]) 360*j/n-180];
    rim=[for (a=angles) cap_point(a,1)];
    roots=[for (a=angles) let(z=hair_hem(a)-2.8) hair_surface(a,z,-0.8,0)+hair_drape(a,z)];
    rows=[for (k=[hair_steps:-1:0]) let(t=max(0.003,k/hair_steps))
        [for (a=angles) cap_point(a,t)]];
    hair_loft(concat([roots,[for (j=idx(rim)) lerp(roots[j],rim[j],0.75)-[0,0,1.1]]],rows));
}

// A lock has a broad convex face and a narrower belly. Both tips have closed ends.
module hair_lock(path,normals,width,depth) {
    rows=[for (i=idx(path)) let(
        tangent=unit(path[min(i+1,len(path)-1)]-path[max(0,i-1)]),
        w=unit(cross(normals[i],tangent)),n=cross(tangent,w))
        [for (j=[0:39]) let(a=j*360/40,f=sin(a),u=cos(a),
            ridge=f>0?1-0.30*bump((u-0.27)/0.14)-0.19*bump((u+0.45)/0.13):0.80)
            path[i]+width[i]*cos(a)*w+depth[i]*f*ridge*n]];
    hair_loft(rows);
}

// The three hem stations are the two shoulders and the tip of a curved sheet.
// Stitch the concave hem across its thickness so the exposed edge follows the brow.
module fringe_panel(root,angles,heights,layer=0) {
    ts=lerpn(0,1,hair_steps);
    n=$preview?64:96;
    curtain=fringe_style=="curtains";
    rows=[for (t=ts) [for (j=[0:n-1]) let(
        q=360*j/n,u=(1+cos(q))/2,f=sin(q),
        h=u<0.5?2*u:2*u-1,i=u<0.5?0:1,
        inner=curtain && (i==0)==(abs(angles[0])<abs(angles[2])),
        hem=lerp(heights[i],heights[i+1],inner?ease(h):i==0?1-cos(90*h):sin(90*h)),
        bearing=lerp(angles[i],angles[i+1],h),
        a=lerp(root+46*(u-0.5),bearing,pow(t,1.45)),
        z=lerp(crown_z-0.45,hem,1-cos(90*t)),
        body=pow(sin(180*t),0.65),edge=ease(abs(f)/0.65),
        channel=1.6*bump((u-0.24-0.12*t)/0.053)+1.25*bump((u-0.73+0.09*t)/0.043),
        fold=0.58*sin(360*(2.6*u-0.14*t))+0.27*cos(360*(5.3*u-0.25*t))-channel,
        relief=f>0?f*(0.42+2.7*body)+edge*fold*pow(sin(180*t),0.6):-abs(f)*(0.36+1.9*body),
        pad=4.0+ease(t*6)*(1.1+layer)+1.25*body+relief)
        hair_surface(a,z,pad,crown_lift+pad-4.4)]];
    polyhedron(points=flatten(rows),faces=concat(
        [for (i=[0:len(rows)-2],j=[0:n-1]) let(a=i*n+j,b=i*n+(j+1)%n)
            each [[a,a+n,b+n],[a,b+n,b]]],
        [for (k=[0,n*(len(rows)-1)],j=[0:n/2-1]) let(
            a=k+j,b=k+j+1,c=k+n-j-1,d=k+(n-j)%n)
            each [if (b!=c) k==0?[a,b,c]:[c,b,a],if (a!=d) k==0?[a,c,d]:[d,c,a]]]),convexity=12);
}

module hair_fringe() {
    tip=hair_brow_z-fringe_drop;
    if (fringe_style=="curtains") for (side=[-1,1]) let(
        heavy=side*(part_offset==0?-1:part_offset)<0,inner=part_offset*55,
        a=[inner,side*(heavy?47:65),side*87],
        z=[tip+(heavy?24:26),tip+(heavy?-2:7),ear_yz.y+19],
        feather=[inner-side*1.5,side*(heavy?32:55),side*(heavy?56:74)],
        edge=[z[0]+0.8,tip+(heavy?-2.7:7),tip+8]) {
        fringe_panel(side*(heavy?26:41),side<0?reverse(a):a,side<0?reverse(z):z,0.35);
        fringe_panel(side*(heavy?21:37),side<0?reverse(feather):feather,side<0?reverse(edge):edge,1.05);
    }
    if (fringe_style=="swept")
        for (p=[[-20,[-77,-53,-27],[18,5,20],0.1],[5,[-57,-32,-4],[15,2,22],0.8],
                [29,[-38,-11,22],[13,0,27],1.4],[66,[12,48,80],[25,5,14],0.4]]) let(
            side=part_offset<0?-1:1,a=side<0?-reverse(p[1]):p[1],
            heights=[for (v=side<0?reverse(p[2]):p[2]) tip+v])
            fringe_panel(side*p[0],a,heights,p[3]);
    if (fringe_style=="layered")
        for (p=[[-50,[-76,-51,-18],[16,1,20],0.3],[-28,[-54,-27,-4],[12,4,20],0.8],
                [-9,[-28,6,26],[21,0,15],1.45],[24,[0,39,65],[20,2,12],0.9],
                [56,[35,62,82],[15,7,14],0.25]])
            fringe_panel(p[0],p[1],[for (v=p[2]) tip+v],p[3]);
}

module cheek_lock(side) {
    ts=lerpn(0,1,hair_steps);
    curtain=fringe_style=="curtains";
    heavy=curtain && side*(part_offset==0?-1:part_offset)<0;
    temple=hair_surface(side*(heavy?68:61),ear_yz.y+20,7.6,0);
    bottom=temple.z*(1-sidelock_length);
    curl=sidelock_bow*(heavy?1.25:curtain?0.50:0.8);
    for (j=[0:1]) let(b=j==0?1:0.34,spread=side*j,
        join=temple+[side*(j*2+0.16*curl),j*1.6,0],
        span=temple.z-bottom,
        c1=join+[side*(-2+0.40*curl+3*j),-3,-0.42*span],
        end=[temple.x-side*(9.5+0.88*curl)+spread*2,
            temple.y-5.3-0.40*curl+2*j,bottom+j*(curtain?3:1.5)],
        c2=[join.x+side*(0.62*curl+(curtain?8:5)*j),end.y-3-0.50*curl,end.z-0.55*curl],
        path=[for (t=ts) let(q=min(1,t/0.48),a=side*lerp(heavy?38:65,heavy?68:61,ease(q)),
            z=lerp(crown_z-1.8,temple.z,1-cos(90*q)))
            t<0.48?hair_surface(a,z,5.1+2.5*ease(q*2),crown_lift+1.1)+
                [side*(j*2+0.16*curl),j*1.6,0]*ease(q):
                bezier_points([join,c1,c2,end],(t-0.48)/0.52)],
        wide=(heavy?10.4:curtain?4.1:6.0)*min(1,3*sidelock_length))
        hair_lock(path,[for (t=ts) [side*(0.58+0.28*t),-0.82,0.45*(1-t)]],
            [for (t=ts) 0.20+b*wide*pow(sin(180*pow(t,0.90)),0.83)],
            [for (t=ts) 0.22+b*(0.6+1.50*sin(180*t))]);
}

// Broad folds sweep behind the ear, dipping below the tie before turning up into it.
module swept_back_locks() {
    bob=back_style=="half_up";
    ts=lerpn(0,1,hair_steps);
    if (!bob) for (side=[-1,1],j=[0:2]) let(
        aa=[for (t=ts) side*bezier_points([62+13*j,83+11*j,142,178],t)],
        zs=[for (t=ts) bezier_points([vault_z+19-8*j,vault_z-11-10*j,
            hair_gather_z-15-6*j,hair_gather_z+8-3*j],t)],
        normals=[for (i=idx(ts)) [sin(aa[i]),-cos(aa[i]),0.38*(1-ts[i])]],
        path=[for (i=idx(ts)) let(t=ts[i],a=aa[i],z=zs[i],base=max(z,hair_hem(a)+1),
            drape=ease(t/0.25)*ease((1-t)/0.22))
            cap_surface(a,base)+[0,0,(z-base)*drape]+normals[i]*(-1.7+4.2*drape)])
        hair_lock(path,normals,[for (t=ts) 0.30+(5.2-0.6*j)*pow(sin(180*t),0.75)],
            [for (t=ts) 0.30+(2.1-0.2*j)*sin(180*t)]);
    if (bob) for (side=[-1,1],j=[0:4]) let(a=side*(106+15*j),
        path=[for (t=ts) let(b=a+side*(8*sin(180*t)-5*t),
            z=lerp(ear_yz.y+12+4*sin(a),hair_hem(a)-1.4-1.8*cos(75*j),t))
            cap_surface(b,z)-3.2*(1-ease(t/0.65))*[sin(b),-cos(b),0]],
        normals=[for (t=ts) [sin(a),-cos(a),0.1]])
        hair_lock(path,normals,[for (t=ts) 0.18+3.6*pow(sin(180*t),0.7)],
            [for (t=ts) 0.20+1.1*sin(180*t)]);
}

// The upper layers of the bob pass over each other at the occiput. Their ends
// tuck into the opposite side, leaving the lower fan loose across the nape.
module half_up_crossing() {
    ts=lerpn(0,1,hair_steps);
    for (j=[-2:2]) let(
        angles=[for (t=ts) 180+j*(2+5.8*gather_size*sin(180*t)+3*t)-12*t*t],
        normals=[for (a=angles) [sin(a),-cos(a),0]],
        path=[for (i=idx(ts)) let(t=ts[i],a=(angles[i]+540)%360-180,
            z=lerp(hair_gather_z-1,hair_hem(a)-3+abs(j)*2,t))
            cap_surface(a,z)+normals[i]*(-0.8+5*gather_size*pow(sin(180*t),0.85))])
        hair_lock(path,normals,[for (t=ts) 0.26+4.6*gather_size*pow(sin(180*t),0.82)],
            [for (t=ts) 0.28+2.2*sin(180*t)]);
    for (side=[-1,1],j=[0,1]) let(
        angles=[for (t=ts) side*lerp(96+11*j,208-4*j,t)],
        zs=[for (t=ts) hair_gather_z+bezier_points([15+7*j,4+8*j,-9+4*j,-3-5*j],t)+side*2.6*t],
        normals=[for (a=angles) [sin(a),-cos(a),0.16]],
        path=[for (i=idx(ts)) let(t=ts[i],a=angles[i],bulge=pow(sin(180*t),0.65))
            cap_surface((a+540)%360-180,zs[i])+normals[i]*(-2+(3.4+j*1.3)*bulge)])
        hair_lock(path,normals,[for (t=ts) 0.4+gather_size*(j==0?5.4:3.4)*sin(180*t)],
            [for (t=ts) 0.30+1.35*sin(180*t)]);
}

// Three interwoven flattened locks follow a common centerline. Each crossing alternates depth.
module hair_plait(path,normals,radii,turns) {
    for (j=[0:2]) {
        strand=[for (i=idx(path)) let(t=i/(len(path)-1),a=360*turns*t+120*j,
            along=unit(path[min(i+1,len(path)-1)]-path[max(0,i-1)]),
            w=unit(cross(normals[i],along)),n=cross(along,w))
            path[i]+radii[i]*(0.60*sin(a)*w+0.22*sin(2*a)*n)];
        hair_lock(strand,normals,[for (r=radii) r*0.53],[for (r=radii) r*0.46]);
    }
}

module accent_braid() {
    temple=braid_detail=="temple";
    ts=lerpn(0,1,hair_steps);
    angles=[for (t=ts) lerp(temple?16:-26,temple?98:83,t)];
    path=[for (i=idx(ts)) let(t=ts[i],a=angles[i],swell=pow(sin(180*t),0.55),
        descent=temple?1-cos(90*t):ease(t/0.84),
        z=lerp(crown_z-3.5,temple?hair_hem(a)+2.4:lerp(hair_brow_z+23,ear_yz.y+17,ease(t)),descent))
        hair_surface(a,z,4.5+(temple?6.4:4.8)*swell,crown_lift+0.3+3.9*swell)];
    hair_plait(path,[for (i=idx(ts)) [sin(angles[i]),-cos(angles[i]),1-ts[i]]],
        [for (t=ts) 1.0+(temple?4.8:3.1)*pow(sin(180*t),0.5)],temple?2.3:2.8);
}

module hanging_braid() {
    ts=lerpn(0,1,2*hair_steps);
    path=[for (t=ts) [4.6*sin(190*t),hair_gather_y+3+9*sin(115*t),hair_gather_z-0.74*braid_length*t]];
    normals=[for (t=ts) BACK];
    hair_plait(path,normals,[for (t=ts) lerp(11.8,4.6,t)],braid_length/38);
    translate(last(path)) {
        scale([1,0.72,1]) cyl(d=10.2,h=2.4,rounding=0.55);
        for (j=[-1:1]) hair_lock([for (t=ts) [j*(1.6+6.3*t*t)+2.0*sin(210*t),
            3.2*sin(180*t)-2*j*t,-0.26*braid_length*t+abs(j)*3*t]],
            normals,[for (t=ts) 0.6+2.2*(1-t)+1.3*sin(180*t)],
            [for (t=ts) 0.6+1.4*(1-t)]);
    }
}

// A coil wraps toward a hollow on its rear face. Loose loops return to this knot
// at different depths so the openings remain visible from the back and in profile.
module gathered_hair() {
    loose=back_style=="loose_bun";
    roll=back_style=="roll";
    half=back_style=="half_up";
    size=gather_size*(roll?[12.7,11.7,16.4]:
        loose?[10.8,9.0,10.2]:[14.6,11.3,13.5]);
    twist=roll?65:155;
    if (back_style=="braid") hanging_braid();
    else if (half) half_up_crossing();
    else translate([0,hair_gather_y+4.7,hair_gather_z])
        yrot(roll?-23:15) {
        hair_loft([for (lat=lerpn(-89.8,89.8,hair_steps)) [for (i=[0:143]) let(a=2.5*i,
            p=[cos(lat)*cos(a),cos(lat)*sin(a),sin(lat)],r=norm([p.x,p.z]),
            az=atan2(p.z-0.12*p.y,p.x+0.18*p.y),
            phase=roll?2*a+720*p.z+32*sin(2*a):5*(az+twist*ease((p.y+1)/2))+22*sin(2*az),
            crease=(roll?0.075:0.043)*hair_ripple(phase)+0.016*cos(2*phase+34)+0.009*cos(4*phase-46),
            k=1+crease*(roll?1:min(1,2.5*r)),indent=roll?0:0.19*bump(r/0.30)*max(0,p.y))
            v_mul(size,[k*p.x,k*p.y-indent,k*p.z])]]);
        ts=lerpn(0,1,hair_steps);
        if (!roll) for (j=[0:2]) let(
            dirs=[for (t=ts) let(e=lerp(-26,72,t),a=139*j+38-twist*ease((1+sin(e))/2))
                [cos(e)*cos(a),sin(e),cos(e)*sin(a)]],
            path=[for (i=idx(ts)) v_mul(size,dirs[i])])
            hair_lock(path,dirs,[for (t=ts) 0.32+2.1*sin(180*t)],
                [for (t=ts) 0.32+1.25*sin(180*t)]);
        if (!loose) for (j=[0,1]) let(
            guides=[[-0.72,0.10,-0.35],[-1.28,0.38,0.23],[-0.78,0.82,0.96],[-0.20,0.48,1.05],
                [0.39,0.25,1.25],[0.92,0.10,0.84],[0.74,-0.06,0.22]],
            path=[for (p=bezpath_curve(guides,splinesteps=ceil(hair_steps/2)))
                v_mul(size,[p.x+j*0.08,p.y+j*0.11,p.z-j*0.16])],us=lerpn(0,1,len(path)))
            hair_lock(path,[for (p=path) unit([p.x,abs(p.y)+1,p.z])],
                [for (t=us) 0.36+(j==0?2.1:0.95)*sin(180*t)],[for (t=us) 0.36+1.1*sin(180*t)]);
        if (loose) for (j=[0:3]) let(
            side=j%2==0?-1:1,k=j<2?1:0.62,
            guides=[[0.1*side,0.12,0.65],[1.65*side,0.60,0.56],
                [1.45*side,1.0,-1.28*k],[0.54*side,1.06,-1.78*k],
                [-0.12*side,0.97,-2.22*k],[-0.69*side,0.52,-1.42*k],[-0.36*side,0.62,-0.55],
                [-0.18*side,0.86,-0.12],[0.32*side,0.88,0.3],[0.24*side,0.47,0.63]],
            path=[for (p=bezpath_curve(guides,splinesteps=ceil(hair_steps/3))) v_mul(size,
                [p.x*(side<0?1.14:0.83)+(j-1.5)*0.15+0.27*min(0,p.z),
                    p.y+(j-1.5)*0.22,p.z*(p.z<0 && j<2?(side<0?1.46:1.19):1)])],
            us=lerpn(0,1,len(path)))
            hair_lock(path,[for (t=us) [0.25*side,1,0.18*sin(360*t)]],
                [for (t=us) 0.85+1.85*sin(180*t)],[for (t=us) 0.65+1.05*sin(180*t)]);
    }
}

// In the loose bun, the two lowest locks slip clear of the ear before tucking
// back into the nape. Their different arcs give the profile a broken edge.
module loose_nape_curls() {
    for (side=[-1,1]) let(
        root=cap_surface(85*side,ear_yz.y+23),
        nape=cap_surface(157*side,hair_gather_z+4),
        temple=cap_surface(97*side,ear_yz.y+4),
        low=temple+[side*(side>0?5:2),8,side>0?-27:-22],
        path=bezpath_curve([root,root+[side*3,6,-8],temple+[side*5,-2,4],temple+[side*4,0,-4],
            temple+[side*3,-3,-14],low+[side*3,-2,-7],low,
            low+[side*4,7,8],nape+[side*7,0,2],nape],splinesteps=ceil(hair_steps/3)),
        us=lerpn(0,1,len(path)))
        hair_lock(path,[for (t=us) [side*0.8,-0.48+0.95*t,0.15]],
            [for (t=us) 0.24+1.24*sin(180*t)],[for (t=us) 0.21+0.78*sin(180*t)]);
}

// Two lifted filaments open over the crown part and settle into its broad curtain.
module crown_curl() {
    for (j=[0,1]) let(side=part_offset>0?-1:1,
        foot=hair_surface(side*8,crown_z-0.20,5,crown_lift),
        end=hair_surface(side*(42+j*14),crown_z-6-j*2,5.3,crown_lift),
        path=bezpath_curve([foot,foot+[side*(-2+j*1.6),-2,8-j*1.6],
            end+[side*(-1+j*1.2),-1,9-j*1.5],end],splinesteps=22),
        us=lerpn(0,1,len(path)))
        hair_lock(path,[for (u=us) [side*0.2,-1,0.35]],
            [for (u=us) 0.30+(1-j*0.38)*sin(180*u)],[for (u=us) 0.24+0.55*sin(180*u)]);
}

module hair_sculpt() {
    union() {
        hair_cap();
        swept_back_locks();
        hair_fringe();
        if (fringe_style=="curtains") crown_curl();
        if (sidelock_length>0) for (side=[-1,1]) cheek_lock(side);
        gathered_hair();
        if (back_style=="loose_bun") loose_nape_curls();
        if (braid_detail!="none") accent_braid();
    }
}

// Sweep each convex keep-out continuously along the reverse of the extraction path.
// Keep ears and shoulders separate so the empty space under the bun stays available.
module hair_keepout(direction) {
    travel=2.5*head_height*direction;
    minkowski() {
        hull() scale(hair_scale) children();
        hull() for (p=[[0,0,0],travel]) translate(p) sphere(r=$slop,$fn=16);
    }
}

module hair_cavity(direction) {
    hair_keepout(direction) union() {
        head_blank();
        xflip_copy() fitted_eye();
        if (brow_projection>0) xflip_copy() eyebrow();
    }
    for (side=[-1,1]) hair_keepout(direction) xscale(side) ear();
    hair_keepout(direction) neck(-45.5);
}

// The joint follows the leading edge of the swept locks, from the part to the ear.
// Its Y coordinate is single-valued at every height, so both halves can slide straight out.
function hair_seam_y(x,z)=let(ear_top=ear_yz.y+12*ear_size,t=(z-ear_top)/(crown_z-ear_top),
    side=contour([[-1,13],[0,13],[0.17,8],[0.32,-3],[0.50,-17],[0.72,-23],[1.3,-23]],t)[0],
    // At the pins both halves meet above the highest point in their direction of travel.
    seat=(1-ease((abs(x)/vault_radius-0.40)/0.40))*ease((t-0.4)/0.40))
    lerp(side,3.35,seat);
module hair_front_mask(gap) {
    xs=concat([110],lerpn(vault_radius,-vault_radius,64),[-110]);
    zs=concat([-90],lerpn(ear_yz.y-10,crown_z+1,72),[crown_z+42]);
    scale(hair_scale) hair_loft([for (z=zs) concat([[-110,-150,z],[110,-150,z]],
        [for (x=xs) [x,hair_seam_y(x,z)+gap/hair_scale.y,z]])]);
}

function hair_crown_at(x,y,lo,hi)=hi-lo<0.025 ? lo : let(z=(lo+hi)/2,s=head_section(z/face_length),
    reach=s[0]*sqrt(max(0,1-pow((y-s[2])/(y<s[2]?s[2]-s[1]:s[3]-s[2]),2))))
    abs(x)<reach?hair_crown_at(x,y,z,hi):hair_crown_at(x,y,lo,z);

module hair_pins(socket=false) {
    for (side=[-1,1]) let(x=side*vault_radius*0.32,y=hair_seam_y(x,crown_z),
        z=hair_crown_at(x,y,vault_z,crown_z),p=v_mul(hair_scale,[x,y,z]),
        d=min(2.6,crown_lift*hair_scale.z*0.48),h=3.5,
        extra=socket?$slop:0)
        translate(p+[0,h/2-0.65,0.47*crown_lift*hair_scale.z])
            xrot(-90) cylinder(h=h+1.3+2*extra,d1=d+2*extra,d2=0.83*d+2*extra,center=true);
}

module fitted_hair(piece) {
    front=piece=="front";
    // The open braided style lifts upward and slightly back. The halves pull straight apart.
    direction=piece=="whole"?unit([0,-0.48,-1]):front?BACK:FWD;
    difference() {
        union() {
            if (piece=="whole") scale(hair_scale) hair_sculpt();
            else if (front) intersection() {
                scale(hair_scale) hair_sculpt();
                hair_front_mask(-$slop/2);
            } else difference() {
                scale(hair_scale) hair_sculpt();
                hair_front_mask($slop/2);
            }
            if (front) hair_pins();
        }
        hair_cavity(direction);
        if (piece=="rear") hair_pins(true);
    }
}

// The chin origin shares the head's sculpt frame. Box anchors refer to the scalp cap.
// For an open fringe, absent cheek locks and a hanging braid, print whole.
// Otherwise print front and rear with the joint toward the bed.
module anime_hair(piece="assembled",anchor="chin",spin=0,orient=UP) {
    size=v_mul(hair_scale,[2*vault_radius+16,104,crown_z+crown_lift-hair_nape_z]);
    attachable(anchor,spin,orient,size=size,cp=[0,3.35*hair_scale.y,size.z/2+hair_nape_z*hair_scale.z],
        anchors=[named_anchor("chin",[0,0,0],DOWN)]) {
        color("#554353") union() {
            if (piece!="assembled") fitted_hair(piece);
            else if (hair_single) fitted_hair("whole");
            else {
                fitted_hair("front");
                fitted_hair("rear");
            }
        }
        children();
    }
}
