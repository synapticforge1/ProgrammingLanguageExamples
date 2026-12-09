#include <stdio.h>
#include <math.h>

typedef struct {
    double x;
    double y;
} Point;

double length(double ax, double ay) {
    return fmax(fabs(ax), fabs(ay));
}

int compare_lengths(double ax, double ay, double bx, double by) {
    double len_a = length(ax, ay);
    double len_b = length(bx, by);
    if (len_a < len_b) {
        return -1;
    } else if (len_a > len_b) {
        return 1;
    } else {
        return 0;
    }
}

int rectangles_overlap(Point a0, Point a1, Point b0, Point b1) {
    return ((fmin(a0.x, a1.x) <= fmax(b0.x, b1.x))
            && (fmin(b0.x, b1.x) <= fmax(a0.x, a1.x))
            && (fmin(a0.y, a1.y) <= fmax(b0.y, b1.y))
            && (fmin(b0.y, b1.y) <= fmax(a0.y, a1.y)));
}

double segment_parameters(Point a0, Point a1, Point b0, Point b1) {
    double axdiff = a1.x - a0.x;
    double aydiff = a1.y - a0.y;
    double bxdiff = b1.x - b0.x;
    double bydiff = b1.y - b0.y;
    double denom = (axdiff * bydiff) - (aydiff * bxdiff);
    double anumer = ((bxdiff * a0.y) - (bydiff * a0.x)
                     + (b0.x * b1.y) - (b1.x * b0.y));
    double ta = anumer / denom;
    if (0.0 <= ta && ta <= 1.0) {
        double bnumer = -((axdiff * b0.y) - (aydiff * b0.x)
                          + (a0.x * a1.y) - (a1.x * a0.y));
        double tb = bnumer / denom;
        if (0.0 <= tb && tb <= 1.0) {
            return ta;
        }
    }
    return -1;
}

typedef struct {
    double c0;
    double c1;
    double c2;
} SPower;

double val(SPower *s, double t) {
    return (s->c0 + (s->c1 * t)) * (1.0 - t) + (s->c2 * t);
}

double center_coef(SPower *s, double t0, double t1) {
    return s->c1 * ((t1 - t0 - t0) * t1 + (t0 * t0));
}

double critical_points(SPower *s) {
    double critpoints = 0;
    if (s->c1 != 0) {
        if (s->c0 == s->c2) {
            critpoints = 0.5;
        } else {
            double t = (0.5 * (s->c2 + s->c1 - s->c0)) / s->c1;
            if (0.0 < t && t < 1.0) {
                critpoints = t;
            }
        }
    }
    return critpoints;
}

typedef struct {
    SPower x;
    SPower y;
} Curve;

Curve from_controls(Point ctl0, Point ctl1, Point ctl2) {
    double c0x = ctl0.x;
    double c0y = ctl0.y;
    double c1x = (2.0 * ctl1.x) - ctl0.x - ctl2.x;
    double c1y = (2.0 * ctl1.y) - ctl0.y - ctl2.y;
    double c2x = ctl2.x;
    double c2y = ctl2.y;
    Curve curve;
    curve.x.c0 = c0x;
    curve.x.c1 = c1x;
    curve.x.c2 = c2x;
    curve.y.c0 = c0y;
    curve.y.c1 = c1y;
    curve.y.c2 = c2y;
    return curve;
}

Point val(Curve *curve, double t) {
    Point point;
    point.x = val(&(curve->x), t);
    point.y = val(&(curve->y), t);
    return point;
}

double critical_points(Curve *curve) {
    double critpoints = critical_points(&(curve->x)) | critical_points(&(curve->y));
    return critpoints;
}

typedef struct {
    Curve curve;
    double t0;
    double t1;
    Point endpt0;
    Point endpt1;
} Portion;

Portion split(Portion *portion, int num_pieces) {
    double k = 1.0 / num_pieces;
    double ts[num_pieces - 1];
    Point vals[num_pieces - 1];
    double t;
    int i;
    for (i = 1; i <= num_pieces; i++) {
        t = (1.0 - (k * i)) * portion->t0 + (k * i) * portion->t1;
        ts[i - 1] = t;
        vals[i - 1] = val(&(portion->curve), t);
    }
    Portion portions[num_pieces];
    for (i = 0; i < num_pieces; i++) {
        portions[i].curve = portion->curve;
        portions[i].t0 = (i == 0) ? portion->t0 : ts[i - 1];
        portions[i].t1 = (i == num_pieces - 1) ? portion->t1 : ts[i];
        portions[i].endpt0 = (i == 0) ? portion->endpt0 : vals[i - 1];
        portions[i].endpt1 = (i == num_pieces - 1) ? portion->endpt1 : vals[i];
    }
    return portions;
}

void find_intersections(Curve *p, Curve *q, double tol) {
    double tp[p->x.c1 != 0 ? 3 : 2];
    double tq[q->x.c1 != 0 ? 3 : 2];
    int i, j;
    int num_pieces = 2;
    double t;
    int num_intersections = 0;
    for (i = 0; i < p->x.c1 != 0 ? 3 : 2; i++) {
        tp[i] = 0.0;
    }
    for (i = 0; i < q->x.c1 != 0 ? 3 : 2; i++) {
        tq[i] = 0.0;
    }
    Portion workload[(p->x.c1 != 0 ? 3 : 2) * (q->x.c1 != 0 ? 3 : 2)];
    int num_workload = 0;
    for (i = 0; i < (p->x.c1 != 0 ? 3 : 2); i++) {
        for (j = 0; j < (q->x.c1 != 0 ? 3 : 2); j++) {
            t = segment_parameters(p->endpt0, p->endpt1, q->endpt0, q->endpt1);
            if (t != -1) {
                tp[num_intersections] = t;
                tq[num_intersections] = t;
                num_intersections++;
            }
        }
    }
    while (num_workload != 0) {
        Portion pportion = workload[num_workload - 1];
        num_workload--;
        Portion qportion = workload[num_workload - 1];
        num_workload--;
        if (rectangles_overlap(pportion.endpt0, pportion.endpt1,
                               qportion.endpt0, qportion.endpt1)) {
            if (pportion.flat_enough(tol)) {
                if (qportion.flat_enough(tol)) {
                    t = segment_parameters(pportion.endpt0, pportion.endpt1,
                                            qportion.endpt0, qportion.endpt1);
                    if (t != -1) {
                        tp[num_intersections] = t;
                        tq[num_intersections] = t;
                        num_intersections++;
                    }
                } else {
                    Portion *qportions = split(&qportion, num_pieces);
                    for (i = 0; i < num_pieces; i++) {
                        workload[num_workload] = qportions[i];
                        num_workload++;
                    }
                }
            } else {
                if (qportion.flat_enough(tol)) {
                    Portion *pportions = split(&pportion, num_pieces);
                    for (i = 0; i < num_pieces; i++) {
                        workload[num_workload] = pportions[i];
                        num_workload++;
                    }
                } else {
                    Portion *pportions = split(&pportion, num_pieces);
                    Portion *qportions = split(&qportion, num_pieces);
                    for (i = 0; i < num_pieces; i++) {
                        for (j = 0; j < num_pieces; j++) {
                            workload[num_workload] = pportions[i];
                            num_workload++;
                            workload[num_workload] = qportions[j];
                            num_workload++;
                        }
                    }
                }
            }
        }
    }
    for (i = 0; i < num_intersections; i++) {
        printf("%f\n", tp[i]);
    }
}

int main() {
    double flatness_tolerance = 0.0001;
    double minimum_spacing = 0.000001;
    Curve p = from_controls((Point) {-1.0, 0.0},
                            (Point) {0.0, 10.0},
                            (Point) {1.0, 0.0});
    Curve q = from_controls((Point) {2.0, 1.0},
                            (Point) {-8.0, 2.0},
                            (Point) {2.0, 3.0});
    find_intersections(&p, &q, flatness_tolerance);
    return 0;
}


