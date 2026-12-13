.pragma library

// Sky, upper air, horizon, valley, sunlight, distant slopes, ridge, ink.
const skies = [
    [-7, "#080e20","#263146","#71687b","#5b5268","#eebca7","#343950","#222738","#080d19"],
    [-3, "#180f26","#482034","#e26950","#85415a","#ffbd88","#7a3749","#3c2036","#100d20"],
    [0, "#0b172a","#263854","#a6acb4","#697f98","#f2deba","#526a82","#273856","#0a1121"],
    [.8,"#09142b","#243659","#fdb775","#a08087","#ffda91","#656185","#263452","#070e20"],
    [4, "#061d2a","#174257","#ffd587","#628c83","#ffdc90","#397274","#163c4a","#061823"]
]
function mix(a,b,f) {
    const x=Qt.color(a),y=Qt.color(b)
    return Qt.rgba(x.r+(y.r-x.r)*f,x.g+(y.g-x.g)*f,x.b+(y.b-x.b)*f,1)
}
function palette(change) {
    let i=1
    while (i<skies.length-1 && skies[i][0]<change) i++
    const a=skies[i-1], b=skies[i]
    const f=Math.max(0,Math.min(1,(change-a[0])/(b[0]-a[0])))
    return a.slice(1).map((x,j)=>mix(x,b[j+1],f))
}
function hash(n) {
    const x=Math.sin(n*17.78+42.14)*42564.825
    return x-Math.floor(x)
}
function noise(x) {
    const i=Math.floor(x)
    return hash(i)*(i+1-x)+hash(i+1)*(x-i)
}
function ridge(x,seed) {
    let y=0
    for (let k=0;k<8;k++) {
        y+=(noise(seed+x)-.5)*Math.pow(.55,k)
        x*=2.12
    }
    return y
}
function band(c,w,h,fn,style) {
    c.beginPath()
    c.moveTo(0,h)
    for (let x=0;x<w;x+=2) c.lineTo(x,fn(x))
    c.lineTo(w,fn(w))
    c.lineTo(w,h)
    c.closePath()
    c.fillStyle=style
    c.fill()
}
function pine(c,x,y,h,n) {
    c.moveTo(x,y-h)
    const detail=h>42 ? 29 : 6
    for (const sign of [-1,1]) {
        for (let k=0;k<detail;k++) {
            const j=sign<0 ? k : detail-1-k
            const f=(j+1)/detail
            const dx=h*(.007+.103*f)*sign*(.52+.65*hash(n+j*sign))
            const level=y-h*(1-.91*f)
            const rise=h*(.016+.056*f)
            if (sign<0) c.lineTo(x+dx*.27,level-rise)
            c.lineTo(x+dx,level)
            if (detail>6) {
                c.lineTo(x+dx*.79,level-rise*.32)
                c.lineTo(x+dx*.91,level-rise*.48)
            }
            if (sign>0) c.lineTo(x+dx*.27,level-rise)
        }
        if (sign<0) {
            c.lineTo(x-h*.009,y-h*.13)
            c.lineTo(x-h*.009,y+.045*h)
            c.lineTo(x+h*.009,y+.045*h)
            c.lineTo(x+h*.009,y-h*.13)
        }
    }
    c.closePath()
}
function paint(c,v,pts,change) {
    const w=v.width,h=v.height,u=v.u
    const [night,air,haze,fog,sun,far,rock,ink]=palette(change)
    const end=pts[pts.length-1],sx=end.x,sy=end.y
    const horizon=Math.max(.48,Math.min(.68,sy/h+.044))
    const sky=c.createLinearGradient(0,0,0,h)
    sky.addColorStop(0,night)
    sky.addColorStop(horizon*.62,air)
    sky.addColorStop(horizon,haze)
    sky.addColorStop(.86,rock)
    c.fillStyle=sky
    c.fillRect(0,0,w,h)
    for (let i=0;i<320;i++) {
        const y=hash(i+1982)*h*.45
        c.fillStyle=Qt.alpha("#e7eeff",(.15+hash(i+95)*.64)*(1-y/(h*.45)))
        const size=.38+hash(i+1182)*1.3
        c.fillRect(hash(i)*w,y,size,size)
    }
    const storm=Math.min(1,Math.max(0,(-change-3.5)/3))
    const radius=u*.031
    const halo=c.createRadialGradient(sx,sy,0,sx,sy,u*.58)
    halo.addColorStop(0,Qt.alpha(sun,.97))
    halo.addColorStop(.12,Qt.alpha(sun,.56))
    halo.addColorStop(.43,Qt.alpha(sun,.18))
    halo.addColorStop(1,Qt.alpha(sun,0))
    c.fillStyle=halo
    c.fillRect(0,0,w,h)
    for (let i=0;i<40;i++) {
        const x=hash(i+75)*w,y=(.25+hash(i+378)*.37)*h
        const l=w*(.04+hash(i)*.27)
        const cloud=c.createLinearGradient(x-l,y,x+l,y)
        cloud.addColorStop(0,Qt.alpha(sun,0))
        cloud.addColorStop(.5,Qt.alpha(sun,.042+storm*.024))
        cloud.addColorStop(1,Qt.alpha(sun,0))
        c.fillStyle=cloud
        c.beginPath()
        c.ellipse(x-l,y,l*2,(.001+hash(i+394)*.008)*h)
        c.fill()
    }
    // Distant ridges fall away around the endpoint.
    for (let j=0;j<3;j++) {
        const tint=mix(haze,far,.29+j*.24)
        const g=c.createLinearGradient(0,h*.36,0,h*.79)
        g.addColorStop(0,tint)
        g.addColorStop(1,mix(fog,haze,.3))
        band(c,w,h,x=>{
            const valley=Math.exp(-Math.pow((x-sx)/(.2*w),2))
            return h*(.455+.057*j+.186*ridge(4*x/w+2,74+j*16)
                +valley*(sy/h-.31))
        },g)
    }
    // Paint a faceted near face whose upper contour is the price path.
    const slope=c.createLinearGradient(0,v.plotTop,0,h*.866)
    slope.addColorStop(0,mix(rock,far,.38))
    slope.addColorStop(.48,rock)
    slope.addColorStop(1,mix(far,fog,.74))
    c.save()
    c.beginPath()
    c.moveTo(0,pts[0].y+u*.026)
    for (const p of pts) c.lineTo(p.x,p.y)
    c.lineTo(w,sy+u*.08)
    c.lineTo(w,h)
    c.lineTo(0,h)
    c.closePath()
    c.fillStyle=slope
    c.fill()
    c.clip()
    for (let i=1;i<pts.length;i++) {
        const a=pts[i-1],b=pts[i],lit=b.y>a.y
        c.beginPath()
        c.moveTo(a.x,a.y)
        c.lineTo(b.x,b.y)
        for(let k=1;k<=5;k++) c.lineTo(b.x+u*(k*.017+hash(i+k)*.026),b.y+u*k*.038)
        c.lineTo(a.x+u*.019,a.y+u*.056)
        c.closePath()
        c.fillStyle=lit ? Qt.alpha(sun,.024+hash(i)*.059) : Qt.alpha(ink,.07+hash(i)*.25)
        c.fill()
    }
    c.restore()
    const rim=c.createLinearGradient(0,0,w,0)
    rim.addColorStop(0,Qt.alpha(sun,.36))
    rim.addColorStop(1,sun)
    c.strokeStyle=rim; c.lineWidth=Math.max(1.1,u*.0017)
    c.lineJoin="round"
    c.beginPath()
    c.moveTo(pts[0].x,pts[0].y)
    for(const p of pts) c.lineTo(p.x,p.y)
    c.stroke()
    const summit=pts.reduce((a,b)=>a.y<b.y?a:b)
    if (Math.abs(summit.x-sx)>radius*1.6 || sy-summit.y>radius*1.6) {
        c.beginPath()
        c.moveTo(summit.x,summit.y)
        c.lineTo(summit.x,summit.y-u*.033)
        c.strokeStyle=sun; c.lineWidth=1; c.stroke()
        c.lineTo(summit.x+u*.019,summit.y-u*.028)
        c.lineTo(summit.x,summit.y-u*.022)
        c.fillStyle=sun; c.fill()
    }
    for (const f of [3.4,1.9,1]) {
        c.beginPath()
        c.arc(sx,sy,f*radius,0,2*Math.PI)
        c.fillStyle=f===1 ? mix(sun,"#fffde0",.72) : Qt.alpha(sun,.123)
        c.fill()
    }
    // A veil of mist separates the tree lines from the market ridge.
    const mist=c.createLinearGradient(0,h*.57,0,h*.9)
    mist.addColorStop(0,Qt.alpha(fog,0))
    mist.addColorStop(.67,Qt.alpha(fog,.69))
    mist.addColorStop(1,rock)
    c.fillStyle=mist
    c.fillRect(0,h*.57,w,h*.43)
    for (let j=0;j<4;j++) {
        const color=mix(rock,ink,.19+j*.27)
        const hill=x=>Math.max(sy+radius*2.15-Math.abs(x-sx)*.41,h*(.766+.068*j+.088*ridge(x/w*3+12,49+j*8)
                +.087*Math.sin(4.5*x/w+1.3*j)-.035*Math.abs(x/w-.5)))
        band(c,w,h,hill,color)
        c.beginPath()
        for (let i=0;i<500;i++) {
            const x=hash(i+374*j)*w
            const height=u*(.005+.009*j)*(.3+hash(i+47)*1.2)
            pine(c,x,hill(x)+height*.1,height,i)
        }
        if (j===3) for(let i=0;i<46;i++) {
            const x=(i%2 ? hash(i)*.18 : 1-hash(i)*.15)*w
            if (Math.abs(x-sx)>radius*1.95) pine(c,x,hill(x)+10,u*(.065+hash(i+21)*.20),i)
        }
        c.fillStyle=color
        c.fill()
    }
    if (storm>0) {
        c.strokeStyle=Qt.alpha("#b4cbe0",.15*storm)
        c.lineWidth=.7
        c.beginPath()
        for(let i=0;i<1600;i++) {
            const x=hash(i)*w,y=hash(i+423)*h
            c.moveTo(x,y)
            c.lineTo(x-u*.006,y+u*.016)
        }
        c.stroke()
    }
}
