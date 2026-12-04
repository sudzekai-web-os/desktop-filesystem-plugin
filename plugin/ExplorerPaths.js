.pragma library

function root(path) {
    const match = typeof path === "string" ? path.match(/^([a-z0-9_-]+):\\/i) : null
    return match ? match[1] + ":\\" : "root:\\"
}

function normalize(path) {
    if (typeof path !== "string" || !/^[a-z0-9_-]+:\\/i.test(path))
        return ""
    const prefix = root(path)
    const segments = path.slice(prefix.length).split(/[\\/]+/).filter(segment => segment !== "")
    if (segments.some(segment => segment === "." || segment === ".."))
        return ""
    return prefix + segments.join("\\")
}

function parent(path) {
    const separator = path.lastIndexOf("\\")
    return separator < root(path).length ? root(path) : path.slice(0, separator)
}

function child(path, name) {
    const directory = normalize(path)
    if (!directory || !name || /[\\/]/.test(name) || name === "." || name === "..")
        return ""
    return directory + (directory === root(directory) ? "" : "\\") + name
}
