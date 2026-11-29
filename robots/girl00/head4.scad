include <BOSL2/std.scad>
$fn=0;$fa=1;$fs=$preview?0.5:0.25;ep=0.01;$slop=0.2;

// Head 4 from research/head4-normal.png. Front is -Y. Facial dimensions
// are in millimetres at the chosen chin-to-crown height of 100 mm.
head_height=100;       // [60:1:160]
width_scale=1;         // [0.85:0.01:1.15]
depth_scale=1;         // [0.85:0.01:1.15]
eye_width=15.6;        // [14.5:0.1:18]
// Height of the eye aperture through the iris
eye_opening=8.8;       // [7:0.1:10]
nose_relief=1;         // [0.75:0.05:1.25]
mouth_width=12;        // [10:0.25:15]

// Each meridian station gives its key, half-width and front, side and back [Y,Z].
// The lower-face loft joins these sections at the upper neck and below the orbits.
stations=[
    [-72,17,[-14.4,-45.5],[4.8,-45.5],[22.08,-45.5]],
    [-69,31,[-23.04,-45.1],[4.8,-41.4],[30.72,-44.1]],
    [-66,44.8,[-25.344,-44.1],[4.8,-35.5],[35.04,-41.5]],
    [-64,45.8,[-25.536,-43.7],[4.8,-34.7],[35.424,-40.2]],
    [-61,40.5,[-22.464,-39.1],[4.704,-31.8],[33.312,-35.6]],
    [-54,26.1,[-14.88,-31.7],[4.224,-23.5],[28.032,-25.8]],
    [-48,18.5,[-11.712,-24],[3.744,-17.5],[23.616,-17.8]],
    [-40,15.2,[-11.52,-13],[3.072,-10.4],[20.064,-10]],
    [-36,14.75,[-12.192,-8],[2.88,-8],[19.2,-8]],
    [-32,14.5,[-13.152,-4],[2.592,-4],[18.432,-4]],
    [-29,14.6,[-13.872,-1],[2.592,-1],[18.288,-1]],
    [-26,14.7,[-14.4,0],[2.592,1],[18.336,2]],
    [23,28.65,[-41.52,23],[-7.104,25.3],[31.104,26.8]],
    [28,29.25,[-40.848,28],[-4.896,28],[32.064,28]],
    [30,29.55,[-40.3584,30],[-4.032,30],[33.504,30]],
    [32,29.9,[-39.84,32],[-3.072,32],[34.848,32]],
    [38,30.7,[-39.072,38],[-1.248,38],[38.112,38]],
    [45,32.5,[-40.944,45],[-0.192,45],[40.608,45]],
    [52,34.6,[-42.432,52],[0.48,52],[41.856,52]],
    [61,35.6,[-41.952,61],[0.768,61],[41.952,61]],
    [70,34.7,[-39.36,70],[0.768,70],[40.512,70]]
];

// Two handles on each span round the meridians into a cubic spline. Their
// weighted midpoint at a station gives adjacent spans the same tangent.
function section_at(table,k)=let(
    i=constrain(len([for (s=table) if (s[0]<=k) 1])-1,0,len(table)-2),
    a=table[max(0,i-1)],b=table[i],c=table[i+1],d=table[min(i+2,len(table)-1)],
    span=c[0]-b[0],t=(k-b[0])/span)
    [for (j=[1:len(b)-1]) let(p=lerp(b[j],c[j],1/3),q=lerp(b[j],c[j],2/3),
        start=lerp(lerp(a[j],b[j],2/3),p,(b[0]-a[0])/(c[0]-a[0])),
        end=lerp(q,lerp(c[j],d[j],1/3),span/(d[0]-b[0])))
        bezier_points([start,p,q,end],t)];

function vault(z)=let(w=35.6*sqrt(1-pow((z-60)/40,2)),
    f=0.96-43.488*sqrt(1-pow((z-55)/45,2)),b=0.96+41.088*sqrt(1-pow((z-59)/41,2)))
    [w,[f,z],[0.96,z],[b,z]];
function station(k)=k<=52 ? section_at(stations,k) : k>=61 ? vault(k) :
    let(m=section_at(stations,k),v=vault(k)) [for (j=[0:3]) lerp(m[j],v[j],ease((k-52)/9))];

function bell(x)=exp(-x*x);
function ease(t)=let(u=constrain(t,0,1)) u*u*(3-2*u);

// Small surface reliefs share the cheek skin. Paired wings and nostril pits
// flank the central tip. The mouth seam follows the two peaks of the upper lip.
function nose(x,z)=let(
    bridge=2.5728*bell((z-29.6)/8.8)*bell(x/(4.05+0.08*max(z-25,0))),
    tip=3.312*bell((z-25.95)/3.05)*exp(-pow(x/3.22,2.85)),
    wing=1.6704*bell((x-2.95)/1.49)*bell((z-24.15)/1.72),
    columella=0.7872*bell(x/1.35)*bell((z-22.7)/1.9),
    nostril=0.9024*bell((x-2.05)/0.85)*bell((z-22.75-0.20*(x-2))/0.51))
    nose_relief*(bridge+tip+wing+columella-nostril);

// Uniform cubic control nets in local anatomical coordinates. Reflecting the
// lip columns across the midline gives the two halves a common tangent.
function cubic_weights(t)=[pow(1-t,3)/6,(4-6*t*t+3*t*t*t)/6,
    (1+3*t+3*t*t-3*t*t*t)/6,t*t*t/6];
function patch_height(net,u,v,mirror=false)=let(i=floor(u),j=floor(v),
    wu=cubic_weights(u-i),wv=cubic_weights(v-j))
    sum([for (b=[0:3],a=[0:3]) let(r=j+b-1,col=mirror?abs(i+a-1):i+a-1)
        if (r>=0 && r<len(net) && col>=0 && col<len(net[0])) wv[b]*wu[a]*net[r][col]]);

// Lip sections follow the seam from the philtrum to the corners. Row spacing
// is 1.5 mm vertically; columns run from the midline to one mouth corner.
lip_sections=[[0.7872,0.2784,0.1152,0.1344,0.096],
    [2.0352,1.3248,0.6336,0.0576,0.0672],
    [0.7392,0.8544,0.7104,-0.0864,-0.192],
    [0.7104,0.1632,0.0288,-0.2304,-0.2304],
    [2.0256,1.0176,0.816,0.4992,0.0864],
    [0.9696,0.7872,0.5664,0.0384,-0.048],
    [-0.432,-0.2592,0.048,-0.1248,-0.144]];
function lips(x,z)=let(t=x/(mouth_width/2),
    seam=13.8+0.20*bell(t/0.18)-0.18*bell((t-0.6)/0.24)+0.10*t*t,
    muzzle=1.872*bell(x/(mouth_width*0.68))*bell((z-18.4)/7.85),
    philtrum=0.24*bell((x-1.19)/0.77)*bell((z-19.2)/2.1),
    pad=t<1.2 && abs(z-seam)<7.5 ?
        patch_height(lip_sections,4*t,(z-seam+4.5)/1.5,true)*(1-ease((6*t-5.2)/2)) : 0,
    lobe=sqrt(max(0,1-pow(t/0.87,2))),
    lower_edge=seam-3.95*lobe,
    lower=0.8448*lobe*ease((z-lower_edge+0.17)/0.95)*(1-ease((z-seam+1.30)/1.35)),
    upper=0.48*bell((t-0.33)/0.42)*bell((z-seam-1.28)/1.40),
    line=(1-ease((t-0.65)/0.41))*bell((z-seam)/0.31))
    muzzle+philtrum+pad+lower+upper-0.576*line;

function section_point(s,a)=let(
    sa=sin(a),ca=cos(a),front=ca>=0,end=front?s[1]:s[3],
    x=s[0]*sa,y=s[2].x+(end.x-s[2].x)*abs(ca)*(1+(front?0.19:0.02)*sa*sa),
    z=end.y+(s[2].y-end.y)*pow(abs(sa),1.76))
    [x,y,z];

function facial_skin(p,a)=let(
    x=p.x,y=p.y,z=p.z,ca=cos(a),front=ca>=0,
    cheek=1.68*bell((x-17.8)/10.7)*bell((z-27.4)/9.8),
    orbit=2.736*bell((x-16.3)/10.2)*bell((z-45.8)/5.6)+
        4.032*bell((x-15.4)/12.1)*bell((z-31.5)/10.2),
    tendon=0.6912*bell((x-3.4-0.26*(z+37))/2.28)*bell((z+15)/19),
    clavicle=1.18*bell((z+38.6-0.095*x)/2)*ease(x/6)*ease((43-x)/11))
    [x,y-(front?ca*ca*(nose(x,z)+lips(x,z)+cheek-orbit+tendon):0),z+(front?ca*clavicle:0)];

function skin_point(s,a)=facial_skin(section_point(s,a),a);

// The aperture and iris have independent centers in the frontal [X,Z] plane.
// A shallow limbal rim makes the iris visible on the unpainted solid.
eye_x=16.24;
eye_z=39.16;
iris_center=[15.96,40.05];
iris_radius=[4.90,5.07];
globe_center=[6.55,-15.024,39.9];
globe_radii=[20.55,19.728];  // frontal radius and depth
function globe_y(x,z)=globe_center.y-globe_radii.y*
    sqrt(max(0,1-(pow(x-globe_center.x,2)+pow(z-globe_center.z,2))/pow(globe_radii.x,2)));
// The outer corner turns back toward the temple, beneath the lid overhang.
function canthus_depth(x)=2.4768*ease((x-eye_x-eye_width*0.15)/(eye_width*0.44));
function iris_distance(p)=norm(v_div(p-iris_center,iris_radius));
function iris_relief(r)=0.144*(1-ease((r-0.955)/0.09));

function sclera(rim,t)=let(
    reach=iris_distance(rim),inner=min(0.95,0.82*reach),outer=min(1.05,0.94*reach),
    d=t<=0.6 ? inner*t/0.6 : t<=0.8 ? lerp(inner,outer,(t-0.6)/0.2) :
        lerp(outer,reach,(t-0.8)/0.2),
    p=lerp(iris_center,rim,d/reach),inner_x=p.x-eye_x+eye_width/2,
    // The short diagonal at the medial corner separates the caruncle from the globe.
    duct=1-ease((inner_x+0.34*(p.y-eye_z+2)-0.88)/0.51),
    iris_tilt=(-0.3456*(p.x-iris_center.x)+0.0864*(p.y-iris_center.y))*(1-ease((d-0.22)/1.08)))
    [p.x,globe_y(p.x,p.y)+canthus_depth(p.x)+iris_tilt-iris_relief(d)-0.2304*duct,p.y];

function lid_point(rim,p,t,c,h)=let(
    s=station(p.y),base=skin_point(s,asin(constrain(p.x/s[0],0,1))).y,
    d=norm(p-rim),upper=ease((h+0.20)/0.76),lateral=ease((c+0.9)/1.75),
    globe=globe_y(rim.x,rim.y),edge=sclera(rim,1).y,
    slope=pow(globe_radii.y/globe_radii.x,2)*
        ((rim.x-globe_center.x)*(p.x-rim.x)+(rim.y-globe_center.z)*(p.y-rim.y))/(globe_center.y-globe),
    roll=(0.288+upper*(0.6432+1.6896*lateral))*(1-exp(-d/0.20))*
        bell((d-0.48-upper*(0.35+0.56*lateral))/(0.95+upper*(0.55+0.63*lateral))),
    crease=(0.2784+0.5472*lateral)*upper*bell((d-1.80-0.88*lateral)/0.74),
    fade=1-ease((t-0.58)/0.42),
    y=lerp(base,edge+0.45*slope,pow(1-t,2)*(1+0.45*t)),
    overlap=(0.09+(0.20+0.28*lateral)*upper)*(1-exp(-d/0.19))*bell(d/0.82))
    [p.x,y+fade*(crease-roll),p.y-fade*h*overlap];

orbit_a=[5,68];
orbit_z=[30,52];
// Two cubic spans per lid trace the wet margin on the frontal reference.
// Coordinates are fractions of eye width and opening, measured from the chord midpoint.
upper_lid=[[-0.5,-0.278],[-0.394,0.205],[-0.236,0.527],[-0.015,0.569],
    [0.160,0.606],[0.412,0.481],[0.5,0.278]];
lower_lid=[[-0.5,-0.278],[-0.355,-0.306],[-0.195,-0.442],[-0.035,-0.437],
    [0.238,-0.443],[0.493,-0.110],[0.5,0.278]];
lid_radii=sort([for (lid=[upper_lid,lower_lid],i=[0:95]) let(
    // Include each corner once when closing the polar outline.
    u=lid==upper_lid ? i/96 : (96-i)/96,
    j=u<0.5?0:3,p=bezier_points(select(lid,j,j+3),2*u-j/3),
    q=v_mul(p,[eye_width,eye_opening]))
    [atan2(q.y,q.x),norm(q)]]);
lid_polar=concat([last(lid_radii)-[360,0]],lid_radii,[lid_radii[0]+[360,0]]);

// Concentric rings carry the globe into the lids, then into the surrounding face.
function eye_point(a,k)=let(
    u=2*(a-orbit_a.x)/(orbit_a.y-orbit_a.x)-1,v=2*(k-orbit_z.x)/(orbit_z.y-orbit_z.x)-1,
    q=max(abs(u),abs(v)),center=[eye_x,eye_z])
    q<1e-10 ? [iris_center.x,globe_y(iris_center.x,iris_center.y)-iris_relief(0),iris_center.y] :
    let(border=skin_point(station(lerp(orbit_z.x,orbit_z.y,(1+v/q)/2)),
            lerp(orbit_a.x,orbit_a.y,(1+u/q)/2)),
        ray=[border.x,border.z]-center,rim=center+unit(ray)*lookup(atan2(ray.y,ray.x),lid_polar),
        c=constrain((rim.x-eye_x)/(eye_width/2),-1,1),
        h=sign(rim.y-eye_z-0.278*eye_opening*c)*sqrt(max(0,1-c*c)))
    q<=0.5 ? sclera(rim,2*q) :
    let(end=[border.x,border.z],rise=(rim.y-eye_z)/eye_opening-0.278*c,
        width=3.6+5.1*max(0,rise)+2.9*max(0,-rise),
        socket=lerp(rim,end,min(0.70,width/norm(end-rim))))
    q<=0.8 ? let(t=(q-0.5)/0.3) lid_point(rim,lerp(rim,socket,t),t,c,h) :
    let(p=lerp(socket,end,(q-0.8)/0.2),s=station(p.y))
        skin_point(s,asin(constrain(p.x/s[0],0,1)));

// More samples across the features, fewer on the plain back of the skull.
// Equal subdivisions on each side of the orbital grid resolve its lid rings.
function meridian_grid(bust,fine)=concat(
    lerpn(bust?-72:-32,-5,(bust?38:19)*fine,false),lerpn(-5,7,12*fine,false),
    lerpn(7,orbit_z.x,64*fine,false),lerpn(orbit_z.x,orbit_z.y,80*fine,false),
    lerpn(orbit_z.y,94,25*fine,false),lerpn(94,98,6*fine,false),
    [for (i=[0:8*fine-1]) 100-2*pow(1-i/(8*fine),2)]);
function angle_grid(fine)=concat(lerpn(0,orbit_a.x,14*fine,false),
    lerpn(orbit_a.x,orbit_a.y,80*fine,false),lerpn(orbit_a.y,124,101*fine,false),
    lerpn(124,180,19*fine,false),[180]);

// Level sections carry the back of the neck into the occiput. Each gives
// height, then half-width, the side meridian Y and the back Y.
nape_sections=[
    [-8,[14.75,2.88,19.2]],[0,[14.65,2.592,18.288]],[7,[16.75,2.304,18.816]],
    [12,[19.7,1.344,20.16]],[17,[23.5,-0.192,23.232]],[22,[26.6,-1.248,27.36]],
    [28,[29.25,-2.4,32.064]],[38,[30.7,-1.248,38.112]],[48,[33.5,0.096,41.28]],
    [60,[35.6,0.96,42.048]]
];
function nape_point(p,a)=let(z=p.z,
    blend=ease((a-89)/22)*ease((z+3)/10)*(1-ease((z-44)/10)))
    blend==0 ? p : let(s=section_at(nape_sections,z)[0],ca=cos(a),
        y=s.y+(s.z-s.y)*abs(ca)*(1+0.02*pow(sin(a),2)))
        lerp(p,[s.x*sin(a),y,z],blend);

// The chin, mandibular body and angle form a single guide from front to back.
// These are control points of its horizontal sweep at 22.5 degree intervals.
mandible=[[0,-36.144,-3.1],[8.3,-34.896,1.2],[17.2,-29.472,7.8],
    [23.5,-18.72,13.1],[27.1,-5.76,19.2],[27.0,6.24,23.4]];

function jaw_section(path,t)=let(i=min(floor(t),len(path)-4),w=cubic_weights(t-i))
    sum([for (j=[0:3]) w[j]*path[i+j]]);

function nape_section(a,z)=let(s=section_at(nape_sections,z)[0])
    [s.x*sin(a),s.y-(s.z-s.y)*cos(a),z];

// These four transverse rings turn from the throat across the underside of
// the jaw. At the back they follow the rounded sections of the nape.
function jaw_meridian(i)=let(a=i*22.5,
    rear=[for (z=[1.2,5.9,11.7,18.6]) nape_section(a,z)])
    i>=len(mandible) ? rear : let(edge=mandible[i],
    n=section_point(station(-32),a),chin=max(0,cos(a)),rise=edge.z-n.z,
    root=[1.06*n.x,n.y-3.696*chin,0],
    throat_z=4.70+(6.1/9.6)*(root.y+16.608),
    inner=[root.x,root.y,throat_z],
    lateral=ease((a-37)/54),
    neckward=lerp(lerp(n,inner,0.56),lerp(n,edge,0.045)+[0,0,0.32*rise],lateral),
    throat=lerp(inner,lerp(n,edge,0.23)+[0,0,0.46*rise],lateral),
    under=lerp(lerp(inner,edge,0.59)-[0,0,0.4],
        lerp(n,edge,0.67)+[0,0,0.245*rise],lateral),
    anterior=[neckward,throat,under,edge],
    back=ease((a-75)/54))
    [for (r=[0:3]) lerp(anterior[r],rear[r],back)];

jaw_meridians=[for (i=[0:8]) jaw_meridian(i)];
function jaw_rings(a)=let(t=a/22.5,i=floor(t),w=cubic_weights(t-i))
    [for (r=[0:3]) sum([for (j=[0:3]) let(h=i+j-1,idx=h<0?-h:h>8?16-h:h,
        v=jaw_meridians[idx][r]) w[j]*[h<0 || h>8 ? -v.x : v.x,v.y,v.z]])];

// The cheek rounds from the chin up to the tangent of the face below the
// orbit. Extending the end tangents joins the cubic loft to the neck and face.
function jaw_path(a)=let(
    n=section_point(station(-32),a),below=section_point(station(-32.1),a),
    high=nape_point(section_point(station(30),a),a),
    upper=nape_point(section_point(station(30.1),a),a),
    rise=(upper-high)/0.1,rings=jaw_rings(a),
    // The tangent handle reaches these fractions of the rise to the next ring.
    tangent=n-below,handle=tangent*((rings[0].z-n.z)/norm(v_div(tangent,[0.53,0.5088,0.53]))),
    edge=last(rings),delta=high-edge,
    bend=delta-delta.z*rise,
    chin_tangent=[0,-0.92*pow(max(0,cos(a)),4)*bend.y,0],
    // Sample the cheek in four equal intervals. Subtract h²/6 times the
    // second derivative to express the arc exactly in cubic B-spline controls.
    cheek=[for (v=[0.25:0.25:1.25]) edge+v*delta+
        (v*(1-v)+1/48)*bend+(v*pow(1-v,2)+(2-3*v)/48)*chin_tangent],
    entry=[n-handle,n,n+handle])
    concat(entry,rings,cheek);

function head_row(k,angles,jaws,base_key)=let(s=station(k),
    in_jaw=k>-32 && k<30,
    t=lookup(k,[[-32,0],[-28,1],[-21,2],[-16,3],[-10,4],[-4,5],
        [3,6],[12,7],[21,8],[30,9]]),
    half=[for (i=idx(angles)) let(a=angles[i],
        orbit=a>orbit_a.x && a<orbit_a.y && k>orbit_z.x && k<orbit_z.y,
        face=in_jaw ? facial_skin(jaw_section(jaws[i],t),a) :
            nape_point(skin_point(s,a),a),
        p=orbit ? eye_point(a,k) : (a>68 && a<124 ? ear_point(face) : face))
        k==base_key ? [p.x,p.y,s[1].y] : p])
    concat(half,[for (j=[len(half)-2:-1:1]) [-half[j].x,half[j].y,half[j].z]]);

function head_mesh(bust,fine)=let(angles=angle_grid(fine),levels=meridian_grid(bust,fine),
    jaws=[for (a=angles) jaw_path(a)],
    rows=[for (k=levels) head_row(k,angles,jaws,levels[0])])
    vnf_tri_array(concat(rows,[[[0,0.96,100]]]),col_wrap=true,cap1=true,reverse=true);

// The helix rolls forward around a recessed concha. Coordinates in the
// pinna are posterior (u) and superior (v), with the lobule tipped forward.
ear_outline=[
    [8.3616,3.42],[7.5936,6.46],[5.9424,8.99],[3.12,11.27],[0.0864,11.93],
    [-2.2944,11.65],[-4.6848,10.01],[-6.1248,8.49],[-6.3264,5.45],[-5.3568,2.67],
    [-4.32,0.89],[-4.2624,-0.88],[-5.2416,-3.66],[-6.2112,-6.45],[-6.2208,-9.23],
    [-4.896,-11.26],[-2.7552,-12.42],[-0.3552,-12.22],[1.4112,-11.21],[3.6672,-8.78],
    [5.8944,-6.20],[7.6224,-3.54],[8.6016,-0.75]];
function ear_boundary(a)=let(
    t=a/360*len(ear_outline),i=floor(t),f=t-i,
    p=[for (j=[-1:2]) ear_outline[posmod(i+j,len(ear_outline))]])
    (pow(1-f,3)*p[0]+(4-6*f*f+3*f*f*f)*p[1]+
        (1+3*f+3*f*f-3*f*f*f)*p[2]+pow(f,3)*p[3])/6;

ear_radii=sort([for (i=[0:143]) let(p=ear_boundary(i*360/144),q=[p.x/7.056,p.y/11.2])
    [atan2(q.y,q.x),norm(q)]]);
ear_polar=concat([last(ear_radii)-[360,0]],ear_radii,[ear_radii[0]+[360,0]]);

// Lateral position of the pinna from lobule to upper rim in 4.45 mm steps.
ear_spine=[29.35,30.65,31.9,32.89,33.71,34.48];
// The helix wraps around the two forks of the antihelix. Their paths lie in
// the profile plane [Y,Z]; ridge height is measured laterally from the bowl.
// Distances in units of the two ridge widths give a rounded elliptical section.
function ear_fold(points,width)=
    [width,smooth_path([for (p=points) v_div(p,width)],relsize=0.30,splinesteps=3,closed=false)];
helix=ear_fold([
    [0.6048,40.13],[1.584,43.04],[3.648,44.81],[6.0768,45.37],[8.5056,44.61],
    [10.8192,42.33],[12.2688,38.86],[12.2016,35.44],[10.8192,31.82],[8.5056,29.52],
    [5.5872,27.7]],[1.248,1.30]);
antihelix=ear_fold([
    [1.1712,29.11],[3.3984,29.65],[5.472,30],[6.8736,31.14],[7.8048,33.04],
    [7.6032,35.14],[6.6336,36.61],[4.6656,38.03],[1.824,38.86]],[1.0944,1.14]);
superior_crus=ear_fold([
    [7.344,35.44],[7.536,37.62],[7.1424,40.13],[5.9808,42.76]],[1.0368,1.08]);
tragus=ear_fold([
    [-0.1248,34.33],[0.144,32.66],[-0.0768,30.84],[-1.0944,29.59]],[1.1328,1.18]);

function ridge(yz,fold)=let(p=v_div(yz,fold[0]),q=path_closest_point(fold[1],p,closed=false)[1])
    bell(norm(p-q));

function ear_spine_height(v)=let(t=(v+11)/4.45,i=floor(t),w=cubic_weights(t-i))
    sum([for (j=[0:3]) w[j]*ear_spine[constrain(i+j-1,0,len(ear_spine)-1)]]);
function pinna_x(yz,u,v)=
    ear_spine_height(v)+(6.1/9.6)*u+
    1.18*ridge(yz,helix)+1.14*ridge(yz,antihelix)+
    0.68*ridge(yz,superior_crus)+1.10*ridge(yz,tragus)-
    1.02*bell((yz.x-3.216)/3.072)*bell((yz.y-32.1)/2.95);

// The upper and posterior helix double back to a smaller attachment at the
// temple. The front and rear surfaces meet along one continuous free margin.
function ear_point(p)=let(v=p.z-34.55,rear=p.y-4.656,u=rear-0.1728*v)
    abs(v)>16 || abs(u)>13.44 ? p :
    let(q=[u/7.056,v/11.2],r=norm(q)/lookup(atan2(q.y,q.x),ear_polar))
    r>=1.33 ? p : let(free=ease((u+4.032)/8.64)*ease((v+11)/4.2),root=0.78,
        t=constrain((r-1)/0.14,0,1),outer=constrain((r-1.14)/0.19,0,1),
        folded=r<=1 ? r : r<=1.14 ? lerp(1,root,ease(t)) : lerp(root,1.33,outer),
        mapped=lerp(r,folded,free),
        ratio=r<1e-8 ? 1 : mapped/r,
        yz=[4.656+rear*ratio,34.55+v*ratio],
        surface=pinna_x(yz,u*ratio,v*ratio),
        height=surface-p.x,raised=(height+sqrt(height*height+0.64))/2,
        attachment=lerp(1-ease((r-0.76)/0.33),1,free),
        roll=attachment*(raised-min(0.85,raised*0.24)*ease((mapped-0.87)/0.13)),
        lift=r<=1 ? roll : r<=1.14 ? roll*cos(90*t) : 0)
        [p.x+lift,yz.x,yz.y];

// BOT is the flat base. With bust=false the same sculpt ends at the upper neck.
module head4(bust=true,anchor=BOT,spin=0,orient=UP) {
    fine=max(1,round(0.5/$fs));
    skin=head_mesh(bust,fine);
    proportions=head_height/100*[width_scale,depth_scale,1];
    points=proportions==[1,1,1] ? skin[0] : [for (p=skin[0]) v_mul(p,proportions)];
    bounds=pointlist_bounds(points);
    attachable(anchor,spin,orient,size=bounds[1]-bounds[0],cp=mean(bounds)) {
        color("#e2cbc0") vnf_polyhedron([points,skin[1]],cp=[0,0,0],convexity=6);
        children();
    }
}
// !head4(); // print

// $vpr=[86,0,28];
// $vpt=[0,0,head_height*0.73];
// $vpd=head_height*4.55;
head4();
