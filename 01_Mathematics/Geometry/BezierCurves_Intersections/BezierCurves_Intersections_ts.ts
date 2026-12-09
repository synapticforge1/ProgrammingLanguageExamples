#! deno run
class Point {
        x: number;
        y: number;
        constructor(x: number, y: number) {
            //assert(typeof x === 'number');
            //assert(typeof y === 'number');
            this.x = x;
            this.y = y;
        }
    }
    
    class SPower {
        c0: number;
        c1: number;
        c2: number;
        constructor(c0: number, c1: number, c2: number) {
            //assert(typeof c0 === 'number');
            //assert(typeof c1 === 'number');
            //assert(typeof c2 === 'number');
            this.c0 = c0;
            this.c1 = c1;
            this.c2 = c2;
        }
        val(t: number): number {
            //assert(typeof t === 'number');
            return (this.c0 + (this.c1 * t)) * (1.0 - t) + (this.c2 * t);
        }
        center_coef(t0: number, t1: number): number {
            //assert(typeof t0 === 'number');
            //assert(typeof t1 === 'number');
            return this.c1 * ((t1 - t0 - t0) * t1 + (t0 * t0));
        }
        critical_points(): Set<number> {
            let critpoints = new Set<number>();
            if (this.c1 !== 0) {
                if (this.c0 === this.c2) {
                    critpoints.add(0.5);
                } else {
                    let t = (0.5 * (this.c2 + this.c1 - this.c0)) / this.c1;
                    if (0.0 < t && t < 1.0) {
                        critpoints.add(t);
                    }
                }
            }
            return critpoints;
        }
    }
    
    class Curve {
        x: SPower;
        y: SPower;
        constructor(x: SPower, y: SPower) {
            //assert(x instanceof SPower);
            //assert(y instanceof SPower);
            this.x = x;
            this.y = y;
        }
        static from_controls(ctl0: Point, ctl1: Point, ctl2: Point): Curve {
            //assert(ctl0 instanceof Point);
            //assert(ctl1 instanceof Point);
            //assert(ctl2 instanceof Point);
            let c0x = ctl0.x;
            let c0y = ctl0.y;
            let c1x = (2.0 * ctl1.x) - ctl0.x - ctl2.x;
            let c1y = (2.0 * ctl1.y) - ctl0.y - ctl2.y;
            let c2x = ctl2.x;
            let c2y = ctl2.y;
            return new Curve(new SPower(c0x, c1x, c2x), new SPower(c0y, c1y, c2y));
        }
        val(t: number): Point {
            //assert(typeof t === 'number');
            return new Point(this.x.val(t), this.y.val(t));
        }
        critical_points(): Set<number> {
            return new Set([...this.x.critical_points(), ...this.y.critical_points()]);
        }
    }
    
    class Portion {
        static default_num_pieces = 2;
        curve: Curve;
        t0: number;
        t1: number;
        endpt0: Point;
        endpt1: Point;
        constructor(curve: Curve, t0: number, t1: number, endpt0: Point, endpt1: Point) {
            //assert(curve instanceof Curve);
            //assert(typeof t0 === 'number');
            //assert(typeof t1 === 'number');
            //assert(endpt0 instanceof Point);
            //assert(endpt1 instanceof Point);
            this.curve = curve;
            this.t0 = t0;
            this.t1 = t1;
            this.endpt0 = endpt0;
            this.endpt1 = endpt1;
        }
        flat_enough(tol: number): boolean {
            let xcentercoef = this.curve.x.center_coef(this.t0, this.t1);
            let ycentercoef = this.curve.y.center_coef(this.t0, this.t1);
            let xlen = this.endpt1.x - this.endpt0.x;
            let ylen = this.endpt1.y - this.endpt0.y;
            return compare_lengths(0.25 * xcentercoef, 0.25 * ycentercoef, tol * xlen, tol * ylen) <= 0;
        }
        *split(num_pieces: number = Portion.default_num_pieces): Generator<Portion> {
            //assert(typeof num_pieces === 'number');
            //assert(num_pieces >= 2);
            let k = 1.0 / num_pieces;
            let ts = [(1.0 - (k * i)) * this.t0 + (k * i) * this.t1 for (let i = 1; i < num_pieces; i++)];
            let vals = [this.curve.val(t) for (let t of ts)];
            ts = [this.t0, ...ts, this.t1];
            vals = [this.endpt0, ...vals, this.endpt1];
            for (let i = 0; i < ts.length - 1; i++) {
                yield new Portion(this.curve, ts[i], ts[i + 1], vals[i], vals[i + 1]);
            }
        }
    }
    
    function find_intersections(p: Curve, q: Curve, tol: number): Generator<[number, number]> {
        //assert(p instanceof Curve);
        //assert(q instanceof Curve);
        let tp = [0.0, ...[...p.critical_points()].sort(), 1.0];
        let tq = [0.0, ...[...q.critical_points()].sort(), 1.0];
        let workload = new Set<[Portion, Portion]>();
        for (let i = 0; i < tp.length - 1; i++) {
            for (let j = 0; j < tq.length - 1; j++) {
                workload.add([new Portion(p, tp[i], tp[i + 1], p.val(tp[i]), p.val(tp[i + 1])),
                              new Portion(q, tq[j], tq[j + 1], q.val(tq[j]), q.val(tq[j + 1]))]);
            }
        }
        while (workload.size !== 0) {
            let [pportion, qportion] = workload.values().next().value;
            workload.delete([pportion, qportion]);
            if (rectangles_overlap(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1)) {
                if (pportion.flat_enough(tol)) {
                    if (qportion.flat_enough(tol)) {
                        let params = segment_parameters(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1);
                        if (params !== null) {
                            let [tp, tq] = params;
                            tp = (1 - tp) * pportion.t0 + tp * pportion.t1;
                            tq = (1 - tq) * qportion.t0 + tq * qportion.t1;
                            yield [tp, tq];
                        }
                    } else {
                        for (let qport of qportion.split()) {
                            workload.add([pportion, qport]);
                        }
                    }
                } else {
                    if (qportion.flat_enough(tol)) {
                        for (let pport of pportion.split()) {
                            workload.add([pport, qportion]);
                        }
                    } else {
                        for (let pport of pportion.split()) {
                            for (let qport of qportion.split()) {
                                workload.add([pport, qport]);
                            }
                        }
                    }
                }
            }
        }
    }
    
    const flatness_tolerance = 0.0001;
    const minimum_spacing = 0.000001;
    const p = Curve.from_controls(new Point(-1.0, 0.0),
                                  new Point(0.0, 10.0),
                                  new Point(1.0, 0.0));
    const q = Curve.from_controls(new Point(2.0, 1.0),
                                  new Point(-8.0, 2.0),
                                  new Point(2.0, 3.0));
    const intersections = new Map<number, [number, Point, number, Point]>();
    for (let [tp, tq] of find_intersections(p, q, flatness_tolerance)) {
        let pval = p.val(tp);
        let qval = q.val(tq);
        if ([...intersections.values()].every(([_, pointp, _, pointq]) => {
            return (minimum_spacing <= length(pval.x - pointp.x, pval.y - pointp.y)) &&
                   (minimum_spacing <= length(qval.x - pointq.x, qval.y - pointq.y));
        })) {
            intersections.set(tp, [tp, pval, tq, qval]);
        }
    }
    console.log();
    console.log('          convex up                ', '                   convex left');
    for (let k of [...intersections.keys()].sort()) {
        let [tp, pointp, tq, pointq] = intersections.get(k);
        console.log(` ${tp.toFixed(8)}   (${pointp.x.toFixed(8)}, ${pointp.y.toFixed(8)})     ${tq.toFixed(8)}   (${pointq.x.toFixed(8)}, ${pointq.y.toFixed(8)})`);
    }
    console.log();
    
    
    