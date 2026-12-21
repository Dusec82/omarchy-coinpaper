.pragma library

// Subtract each window from the still-visible desktop. Overlapping windows
// must not hide a gap elsewhere, even when their summed area exceeds the screen.
function subtract(visible, x, y, right, bottom) {
    const next = []
    for (const [l,t,r,b] of visible) {
        const x1 = Math.max(l,x), x2 = Math.min(r,right)
        const y1 = Math.max(t,y), y2 = Math.min(b,bottom)
        if (x1 >= x2 || y1 >= y2) {
            next.push([l,t,r,b])
            continue
        }
        if (t < y1) next.push([l,t,r,y1])
        if (b > y2) next.push([l,y2,r,b])
        if (l < x1) next.push([l,y1,x1,y2])
        if (r > x2) next.push([x2,y1,r,y2])
    }
    return next
}

function covered(screen, monitor, windows) {
    if (!screen || !monitor || !monitor.activeWorkspace || !screen.width || !screen.height) return false
    const info = monitor.lastIpcObject || {}
    const special = info.specialWorkspace && info.specialWorkspace.name
    const activeId = monitor.activeWorkspace.id
    const reserved = info.reserved || [0,0,0,0]
    const left = screen.x + reserved[0], top = screen.y + reserved[1]
    const right = screen.x+screen.width-reserved[2], bottom = screen.y+screen.height-reserved[3]
    if (!(right > left && bottom > top)) return false
    let visible = [[left,top,right,bottom]]
    for (const win of windows) {
        if (!win) continue
        const ipc = win.lastIpcObject
        if (!ipc || !ipc.at || !ipc.size || ipc.hidden || ipc.mapped === false || ipc.visible === false) continue
        if (ipc.opacity < 1 || ipc.opaque === false) continue
        const workspace = win.workspace || ipc.workspace
        if (!ipc.pinned && (!workspace || (workspace.id !== activeId
                && !(special && workspace.name === special)))) continue
        const [x,y] = ipc.at, [w,h] = ipc.size
        if (![x,y,w,h].every(Number.isFinite) || w <= 0 || h <= 0) continue
        // Hyprland rounds the outer edges at fractional monitor scales.
        visible = subtract(visible, x <= left+1 ? left : x, y <= top+1 ? top : y,
            x+w >= right-1 ? right : x+w, y+h >= bottom-1 ? bottom : y+h)
        if (!visible.length) return true
    }
    return false
}
