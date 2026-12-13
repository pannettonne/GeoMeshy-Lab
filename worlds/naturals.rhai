const SEED = 19;
const TITLE = "Naturals Discovery Island";
const EXPECT = #{ width: [40, 100] };
fn put(isl,m,x,z,rot,scale) { m.scale(scale).rotate("y",rot).move(x,isl.height(x,z)-0.05,z) }
fn build() {
 let isl = scenery::island(19,27);
 isl.add_flat(0,0,7);
 isl.add_flat(0,-12,6);
 isl.add_flat(12,0,6);
 isl.add_flat(0,12,6);
 isl.add_flat(-12,0,6);
 isl.add_path([[0,0],[0,-6],[0,-12]]);
 isl.add_path([[0,0],[6,0],[12,0]]);
 isl.add_path([[0,0],[0,6],[0,12]]);
 isl.add_path([[0,0],[-6,0],[-12,0]]);
 let parts=[isl.ground(),isl.cliffs(),isl.water()];
 parts.push(put(isl,arch::house(21).named("heart_house"),-7,-12,0,0.65));
 parts.push(put(isl,arch::house(22).named("lungs_house"),12,-7,90,0.65));
 parts.push(put(isl,arch::house(23).named("brain_house"),7,12,180,0.65));
 parts.push(put(isl,arch::house(24).named("stomach_house"),-12,7,270,0.65));
 let r=rng(98);
 for k in 0..28 {
  let a=k*2.0*PI()/28.0;
  let d=r.range(19.0,22.0);
  let x=cos(a)*d; let z=sin(a)*d;
  if !isl.inside(x,z,2) { continue; }
  let m=if k%3==0 {scenery::tree(100+k,true)} else if k%3==1 {scenery::pine(100+k)} else {scenery::tree(100+k)};
  parts.push(put(isl,m.named("tree_"+k.to_string()),x,z,r.range(0,360),0.7));
 }
 for k in 0..12 {
  let a=k*2.0*PI()/12.0+0.2; let x=cos(a)*23; let z=sin(a)*23;
  if isl.inside(x,z,1) {parts.push(put(isl,scenery::rocks(200+k,false).named("rock_"+k.to_string()),x,z,0,0.5));}
 }
 join(parts)
}
