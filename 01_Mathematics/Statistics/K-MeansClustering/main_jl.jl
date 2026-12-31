# Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
# Transliterated from main_go.go (the Rosetta Code Julia solution needs the Clustering package). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
# Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
using Printf

mutable struct Minstd
    state::Int
end

function next!(r::Minstd)
    r.state = r.state * 48271 % 2147483647
end

randfloat(r::Minstd) = next!(r) / 2147483647

randint(r::Minstd, n) = next!(r) % n

gauss(r::Minstd, mean, stdv) = mean + stdv * (sum(next!(r) for _ in 1:12) / 2147483647 - 6)

togrid(v) = floor(v * 16 + 0.5) / 16

struct R2
    x::Float64
    y::Float64
end

mutable struct R2C
    p::R2
    c::Int  # cluster number
end

"The index of the nearest mean to a given point, and the distance to it."
function nearest(p::R2, mean)
    imin = 1
    dmin = hypot(p.x - mean[1].x, p.y - mean[1].y)
    for i in 2:length(mean)
        d = hypot(p.x - mean[i].x, p.y - mean[i].y)
        if d < dmin
            dmin = d
            imin = i
        end
    end
    imin, dmin
end

"The ++ part: generates the initial means for the k-means algorithm."
function kmppseeds(r, k, data)
    s = [data[randint(r, length(data)) + 1].p]
    while length(s) < k
        d2 = [nearest(p.p, s)[2]^2 for p in data]
        target = randfloat(r) * sum(d2)
        j = 1
        total = d2[1]
        while total < target
            j += 1
            total += d2[j]
        end
        push!(s, data[j].p)
    end
    s
end

"The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0."
function centroids(k, data)
    x, y, len = zeros(k), zeros(k), zeros(Int, k)
    for p in data
        x[p.c] += p.p.x
        y[p.c] += p.p.y
        len[p.c] += 1
    end
    [R2(x[i] / max(1, len[i]), y[i] / max(1, len[i])) for i in 1:k], len
end

"Lloyd's algorithm"
function kmeans!(data, seeds)
    for p in data
        p.c = nearest(p.p, seeds)[1]
    end
    while true
        mean, _ = centroids(length(seeds), data)
        changes = 0
        for p in data
            cmin, _ = nearest(p.p, mean)
            if cmin != p.c
                changes += 1
                p.c = cmin
            end
        end
        changes == 0 && return
    end
end

kmpp!(r, k, data) = kmeans!(data, kmppseeds(r, k, data))

struct ECParam
    k::Int
    npoints::Int
    xbox::Int
    ybox::Int
    stdv::Int
end

"k origin points are picked in a box; the data are normally distributed around them."
function genecdata(r, ec)
    orig, data = R2[], R2C[]
    for i in 1:ec.k
        x = randfloat(r) * ec.xbox
        y = randfloat(r) * ec.ybox
        push!(orig, R2(x, y))
        for _ in 1:ec.npoints ÷ ec.k
            px = togrid(gauss(r, x, ec.stdv))
            py = togrid(gauss(r, y, ec.stdv))
            push!(data, R2C(R2(px, py), i))
        end
    end
    orig, data
end

function vis(r, ec, data, fn)
    colors = [[randint(r, 10) for _ in 1:3] for _ in 1:ec.k]
    width = ec.xbox + 2ec.stdv
    height = ec.ybox + 2ec.stdv
    im = fill([9, 9, 9], width, height)  # stored column by column, so im[:, y] is a row of the image
    for p in data
        imx = floor(Int, p.p.x) + ec.stdv
        imy = floor(Int, ec.ybox - p.p.y) + ec.stdv
        if 0 <= imx < width && 0 <= imy < height
            im[imx + 1, imy + 1] = colors[p.c]
        end
    end
    open(fn, "w") do f
        print(f, "P3\n$width $height\n9\n")
        for row in eachcol(im)
            println(f, join(Iterators.flatten(row), " "))
        end
    end
    checksum = foldl((total, v) -> (total * 31 + v) % 1000003, Iterators.flatten(im); init = 0)
    println("Wrote $fn: $(width)x$height, checksum $checksum")
end

function main()
    r = Minstd(1)
    ec = ECParam(6, 30000, 300, 200, 30)

    origin, data = genecdata(r, ec)
    vis(r, ec, data, "origin.ppm")
    println("\nData set origins:\n    x      y")
    for o in origin
        @printf("%5.1f  %5.1f\n", o.x, o.y)
    end

    kmpp!(r, ec.k, data)

    println("\nCluster centroids, mean distance from centroid, number of points:")
    println("    x      y  distance  points")
    cent, len = centroids(ec.k, data)
    dist = zeros(ec.k)
    for p in data
        dist[p.c] += hypot(p.p.x - cent[p.c].x, p.p.y - cent[p.c].y)
    end
    for i in 1:ec.k
        @printf("%5.1f  %5.1f  %8.1f  %6d\n", cent[i].x, cent[i].y, dist[i] / max(1, len[i]), len[i])
    end
    println()
    vis(r, ec, data, "clusters.ppm")
end

main()
