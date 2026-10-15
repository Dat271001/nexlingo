// Editable vector and animation source. Rebuild scene.rml with Node, then Rive CLI.
import {writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';

let serial = 100;
const ids = {};
const id = name => ids[name] ??= `0:${serial++}`;
const attrs = values => Object.entries(values).map(([k,v]) => ` ${k}="${v}"`).join('');
const tag = (type, values = {}, children = '') => `<${type}${attrs(values)}>${children}</${type}>`;
const paint = color => tag('Fill', {name:'Fill'}, tag('SolidColor', {colorValue:color,name:'Color'}));
const outline = (color,thickness) => tag('Stroke', {name:'Outline',thickness,cap:'round',join:'round'}, tag('SolidColor',{colorValue:color,name:'Color'}));
const blue='FF1675F5', cyan='FF53E4F1', white='FFF8FCFF', navy='FF132D60', edge='FFBBDAEF';
function shape(name,x,y,w,h,color,{round=0,ellipse=false,stroke=null,rotation=0}={}) {
  return tag('Shape',{name,id:id(name),x,y,rotation},
    tag(ellipse?'Ellipse':'Rectangle',{name:'Path',width:w,height:h,originX:0.5,originY:0.5,...(!ellipse?{cornerRadiusTL:round}:{})})+
    (color?paint(color):'')+(stroke?outline(...stroke):''));
}
const oval=(n,x,y,w,h,c,o={})=>shape(n,x,y,w,h,c,{ellipse:true,...o});
const group=(name,x,y,children,extra={})=>tag('Node',{name,id:id(name),x,y,...extra},children);
const eye=(name,x)=>group(name,x,-8,
  oval(`${name} glint`,-4,-12,12,16,white)+
  oval(`${name} small glint`,8,13,5,6,cyan)+
  oval(`${name} pupil`,2,3,32,46,'FF061C45')+
  oval(`${name} iris`,2,5,50,65,blue)+
  oval(`${name} cyan rim`,2,8,52,68,cyan)+
  oval(`${name} white`,0,0,73,93,white));
const happyEye=(name,x)=>group(name,x,-8,
  tag('Shape',{name:`${name} arc`},tag('PointsPath',{name:'Smile arc',isClosed:false},
    tag('StraightVertex',{x:-27,y:8})+
    tag('CubicMirroredVertex',{x:0,y:-12,rotation:0,distance:17})+
    tag('StraightVertex',{x:27,y:8}))+outline(cyan,8)),{opacity:0});

const antenna=group('Antenna',0,-146,
  oval('Antenna highlight',-4,-31,9,9,white)+
  oval('Antenna orb',0,-25,31,31,blue,{stroke:[cyan,4]})+
  oval('Antenna orbit',0,-4,92,19,null,{stroke:[cyan,4]})+
  shape('Antenna stem',0,6,13,42,blue,{round:6})+
  shape('Antenna base',0,23,49,15,blue,{round:6}));
const head=group('Head',0,-88,
  group('Mouth',0,55,
    oval('Tongue',0,10,25,9,'FF8297FF')+
    shape('Smile light',0,-7,37,4,cyan,{round:2})+
    tag('Shape',{name:'Smile',id:id('Smile')},
      tag('PointsPath',{name:'Smile path',isClosed:true},
        tag('StraightVertex',{x:-25,y:-9,radius:3})+
        tag('StraightVertex',{x:25,y:-9,radius:3})+
        tag('CubicMirroredVertex',{x:0,y:18,rotation:3.14159265,distance:17}))+paint('FF061C45')))+
  shape('LeftBrow',-65,-70,48,10,cyan,{round:5,rotation:-0.13})+
  shape('RightBrow',65,-70,48,10,cyan,{round:5,rotation:0.13})+
  happyEye('LeftHappyEye',-65)+happyEye('RightHappyEye',65)+
  eye('LeftEye',-65)+eye('RightEye',65)+
  shape('FacePanel',0,0,260,194,navy,{round:66,stroke:['FF294D8B',5]})+
  shape('HeadShell',0,-2,296,233,white,{round:82,stroke:[edge,5]})+
  oval('Left ear light',-154,1,22,91,cyan)+
  oval('Left ear',-155,0,50,129,white,{stroke:[blue,6]})+
  oval('Right ear light',154,1,22,91,cyan)+
  oval('Right ear',155,0,50,129,white,{stroke:[blue,6]})+
  antenna);
const chest=group('ChestCore',0,104,
  oval('Core glint',-8,-10,13,13,white)+
  oval('Core center',0,0,40,40,blue)+
  oval('Core ring',0,0,54,54,null,{stroke:[cyan,7]})+
  oval('Core housing',0,0,72,72,white,{stroke:[edge,3]}));
const right=group('RightArm',94,77,
  group('RightHand',95,-80,
    oval('Palm core',0,4,21,21,cyan)+
    shape('Palm',0,0,46,49,white,{round:18,stroke:[edge,3]})+
    shape('Thumb',-24,2,17,31,white,{round:8,rotation:-0.6})+
    shape('Finger 1',-14,-25,13,32,blue,{round:6,rotation:-0.2})+
    shape('Finger 2',2,-31,13,34,blue,{round:6})+
    shape('Finger 3',17,-26,13,30,blue,{round:6,rotation:0.2}))+
  shape('Right forearm',68,-39,39,77,white,{round:19,rotation:0.65,stroke:[edge,3]})+
  oval('Right joint',27,-8,33,33,navy)+
  shape('Right upper arm',11,2,43,45,blue,{round:19}));
const left=group('LeftArm',-92,83,
  group('LeftHand',-41,70,
    shape('Left thumb',16,5,17,30,blue,{round:8,rotation:-0.3})+
    shape('Left palm',0,0,36,43,white,{round:15,stroke:[edge,3]})+
    shape('Left fingertips',-8,18,21,18,blue,{round:8}))+
  shape('Left forearm',-24,38,40,65,white,{round:20,rotation:0.5,stroke:[edge,3]})+
  oval('Left joint',-13,14,29,29,navy)+
  shape('Left upper arm',0,0,42,44,blue,{round:18}));
const body=group('Body',0,103,
  shape('Body seam',0,63,64,6,blue,{round:3})+
  shape('Body shell',0,0,150,158,white,{round:62,stroke:[edge,4]})+
  shape('Body accent',0,16,170,112,blue,{round:50})+
  shape('Neck',0,-90,54,31,navy,{round:10}));
const hover=group('Glow',0,219,
  oval('Hover inner',0,1,47,10,white)+
  oval('Hover ring',0,0,83,21,null,{stroke:[cyan,5]})+
  oval('Hover light',0,0,101,28,'3353E4F1')+
  oval('Hover dot',0,29,14,14,cyan));
const root=group('Root',250,279,head+chest+right+left+body+hover);

// Every timeline keys the same properties so interrupted states restore the pose.
const properties=[['Root',14,279],['Root',15,0],['Head',15,0],
  ['LeftEye',17,1],['RightEye',17,1],['LeftEye',13,-65],['RightEye',13,65],
  ['LeftEye',18,1],['RightEye',18,1],['LeftHappyEye',18,0],['RightHappyEye',18,0],
  ['Mouth',17,1],['RightArm',15,0],['LeftArm',15,0],
  ['Head',14,-88],['Mouth',16,1],['RightHand',15,0],
  ['LeftBrow',14,-70],['RightBrow',14,-70],
  ['LeftBrow',15,-.13],['RightBrow',15,.13],
  ['Antenna',15,0],['ChestCore',16,1],['ChestCore',17,1],['Glow',18,0.8]];
const names=['idle','greeting','thinking','listening','speaking','success','celebrate','encourage'];
const lengths=[240,48,180,120,72,40,54,180];
const oneshots=new Set([1,5,6]);
function keys(mode,name,property,base) {
  const d=lengths[mode];
  const wave=(amplitude)=>[[0,base],[d*.25,base+amplitude],[d*.5,base],[d*.75,base-amplitude],[d,base]];
  const pose=(value)=>[[0,base],[d*.25,value],[d*.6,value],[d,base]];
  if(name.includes('Eye')&&property===18&&mode===6) return pose(name.includes('Happy')?1:0);
  if(name.includes('Brow')&&[1,5,6,7].includes(mode)) {
    if(property===14) return pose(mode===7?(name==='LeftBrow'?-78:-73):-79);
    return pose((name==='LeftBrow'?-1:1)*(mode===7?.24:.06));
  }
  if(name==='Head'&&property===14&&mode===7) return [[0,base],[20,base+5],[38,base],[58,base+3],[78,base],[d,base]];
  if(name==='Mouth'&&property===16&&[1,5,6,7].includes(mode)) return pose(mode===7?1.1:1.25);
  if(name==='Mouth'&&property===17&&[1,5,6,7].includes(mode)) return pose(mode===7?.65:mode===6?1.4:1.15);
  if(name==='RightHand'&&[1,6,7].includes(mode)) return wave(mode===7?-.12:-.25);
  if(name==='RightArm'&&mode===7) return [[0,base],[25,-.14],[65,-.09],[100,base],[d,base]];
  if(name==='Root'&&property===14) {
    if(oneshots.has(mode)) return [[0,base],[d*.3,base-(mode===6?18:mode===5?11:3)],[d*.6,base+2],[d,base]];
    return [[0,base],[d/2,base-3],[d,base]];
  }
  if(name.includes('Eye')&&property===17) {
    if(mode===0) return [[0,1],[150,1],[156,.08],[162,1],[d,1]];
    if(mode===5) return pose(name==='RightEye'?.1:.92);
    if(mode===6) return [[0,1],[14,.38],[35,.38],[d,1]];
    if(mode===1) return [[0,1],[15,1],[19,.12],[23,1],[d,1]];
    if(mode===7) return [[0,1],[22,.82],[70,.82],[108,1],[128,.1],[136,1],[d,1]];
  }
  if(name.includes('Eye')&&property===13&&mode===2) return wave(4);
  if(name==='Head'&&property===15) return wave(mode===2||mode===7?.05:.012);
  if(name==='RightArm'&&mode===1) return [[0,0],[9,-.27],[19,.12],[29,-.27],[39,.1],[48,0]];
  if(name==='RightArm'&&mode===6) return wave(-.36);
  if(name==='LeftArm'&&mode===6) return wave(.13);
  if(name==='Antenna') return wave(.025);
  if(name==='Mouth'&&property===17&&mode===4) return [[0,1],[12,.45],[24,1.1],[36,.6],[48,1.05],[60,.5],[72,1]];
  if(name==='ChestCore'&&(mode===3||mode===4)) return wave(mode===3?.045:.025);
  if(name==='Glow') return wave(oneshots.has(mode)?.17:.08);
  return [[0,base],[d,base]];
}
const animations=names.map((name,mode)=> {
  const objects=new Map();
  for(const [node,prop,base] of properties) {
    const frames=keys(mode,node,prop,base).map(([frame,value])=>tag('KeyFrameDouble',
      {frame:Math.round(frame),value,interpolationType:'cubic'},
      tag('CubicEaseInterpolator',{x1:.42,y1:0,x2:.58,y2:1}))).join('');
    objects.set(node,(objects.get(node)||'')+tag('KeyedProperty',{propertyKey:prop},frames));
  }
  return tag('LinearAnimation',{name,id:id(`animation-${mode}`),duration:lengths[mode],fps:60,
    loopValue:oneshots.has(mode)?'oneShot':'loop'},[...objects].map(([node,content])=>
      tag('KeyedObject',{objectId:id(node)},content)).join(''));
}).join('');
for(let n=0;n<8;n++) id(`state-${n}`);
for(const n of oneshots) id(`hold-${n}`);
const transition=(target,mode)=>tag('StateTransition',{stateToId:id(target),duration:160,enableEarlyExit:true},
  tag('TransitionNumberCondition',{inputId:id('mode'),opValue:'equal',value:mode}));
const replay=mode=>tag('StateTransition',{stateToId:id(`state-${mode}`),duration:100,enableEarlyExit:true},
  tag('TransitionTriggerCondition',{inputId:id('replay')})+
  tag('TransitionNumberCondition',{inputId:id('mode'),opValue:'equal',value:mode}));
const outgoing=excluded=>names.map((_,n)=>n===excluded?'':transition(`state-${n}`,n)).join('');
const states=names.map((_,n)=>tag('AnimationState',{id:id(`state-${n}`),animationId:id(`animation-${n}`),
  x:180+n*180,y:0,reset:true},replay(n)+outgoing(n)+(oneshots.has(n)?tag('StateTransition',
    {stateToId:id(`hold-${n}`),duration:100,enableExitTime:true,exitTimeIsPercetange:true,exitTime:100}):''))).join('')+
  [...oneshots].map(n=>tag('AnimationState',{id:id(`hold-${n}`),animationId:id('animation-0'),
    x:180+n*180,y:220,reset:true},replay(n)+outgoing(n))).join('');
const machine=tag('StateMachine',{name:'MascotStateMachine',id:id('machine')},
  tag('StateMachineNumber',{name:'mode',id:id('mode'),value:0})+
  tag('StateMachineTrigger',{name:'replay',id:id('replay')})+
  tag('StateMachineLayer',{name:'Behavior',id:id('layer')},
    tag('AnyState',{x:0,y:-140})+tag('ExitState',{x:180,y:-140})+
    tag('EntryState',{x:0,y:0},tag('StateTransition',{stateToId:id('state-0')}))+states));
const scene=tag('Rive',{version:1,kind:'fragment'},tag('Artboard',
  {id:'0:2',name:'NexLingoMascot',width:500,height:608,styleId:id('style'),defaultStateMachineId:id('machine')},
  tag('LayoutComponentStyle',{name:'Artboard style',id:id('style')})+group('Stage',0,28,root)+animations+machine));
writeFileSync(fileURLToPath(new URL('scene.rml',import.meta.url)),scene.replaceAll('><','>\n<')+'\n');
