// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The tree is built as in the RC solution, but each segment is sorted in place (the RC code sorts a copy made by slice(),
// which leaves the nodes unsorted). The search is Moore's table 6.4, as in main_py.py, so that the visited-node count
// is the same in every language (the RC search counts nodes differently).
/**
 * Class for representing a point. coordinate_type must be a numeric type.
 */
class Point {
  constructor(coords) {
    if (Array.isArray(coords)) {
      this.coords = [...coords];
    } else if (coords instanceof Object) {
      this.coords = Array.from(coords);
    }
  }

  /**
   * Returns the coordinate in the given dimension.
   *
   * @param {number} index dimension index (zero based)
   * @return {number} coordinate in the given dimension
   */
  get(index) {
    return this.coords[index];
  }

  /**
   * Returns the distance squared from this point to another point.
   *
   * @param {Point} pt another point
   * @return {number} distance squared from this point to the other point
   */
  distance(pt) {
    let dist = 0;
    for (let i = 0; i < this.coords.length; ++i) {
      const d = this.get(i) - pt.get(i);
      dist += d * d;
    }
    return dist;
  }

  toString() {
    return `[${this.coords.map((c) => c.toFixed(6)).join(', ')}]`;
  }
}

/**
 * JavaScript k-d tree implementation, based on the C++ version.
 */
class KDTree {
  constructor(pointsOrGenerator, count) {
    this.nodes = [];
    this.dimensions = 0;
    this.root = null;

    if (typeof pointsOrGenerator === 'function' && typeof count === 'number') {
      // Constructor with generator function
      for (let i = 0; i < count; ++i) {
        const point = pointsOrGenerator();
        if (i === 0) {
          this.dimensions = point.coords.length;
        }
        this.nodes.push({ point, split: 0, left: null, right: null });
      }
    } else if (Array.isArray(pointsOrGenerator)) {
      // Constructor with array of points
      this.nodes = pointsOrGenerator.map(point => ({ point, split: 0, left: null, right: null }));
      if (this.nodes.length > 0) {
        this.dimensions = this.nodes[0].point.coords.length;
      }
    }

    if (this.nodes.length > 0) {
      this.root = this.makeTree(0, this.nodes.length, 0);
    }
  }

  /**
   * Builds the tree recursively
   */
  makeTree(begin, end, index) {
    if (end <= begin) return null;

    // Sort the segment in place; the median is the middle element.
    const segment = this.nodes.slice(begin, end).sort((a, b) => a.point.get(index) - b.point.get(index));
    for (let i = 0; i < segment.length; ++i) this.nodes[begin + i] = segment[i];
    const n = begin + Math.floor((end - begin) / 2);
    this.nodes[n].split = index;

    // Update index for the next level
    const nextIndex = (index + 1) % this.dimensions;

    // Recursively build left and right subtrees
    this.nodes[n].left = this.makeTree(begin, n, nextIndex);
    this.nodes[n].right = this.makeTree(n + 1, end, nextIndex);

    return this.nodes[n];
  }

  /**
   * Moore's table 6.4: nearest point, its squared distance and the nodes visited.
   */
  nn(kd, target, maxDistSqd) {
    if (!kd) return { nearest: null, distSqd: Infinity, nodesVisited: 0 };

    let nodesVisited = 1;
    const s = kd.split;
    const pivot = kd.point;
    const targetInLeft = target.get(s) <= pivot.get(s);
    const nearerKd = targetInLeft ? kd.left : kd.right;
    const furtherKd = targetInLeft ? kd.right : kd.left;

    const n1 = this.nn(nearerKd, target, maxDistSqd);
    let nearest = n1.nearest;
    let distSqd = n1.distSqd;
    nodesVisited += n1.nodesVisited;

    if (distSqd < maxDistSqd) maxDistSqd = distSqd;
    let d = pivot.get(s) - target.get(s);
    d *= d;
    if (d > maxDistSqd) return { nearest, distSqd, nodesVisited };
    d = pivot.distance(target);
    if (d < distSqd) {
      nearest = pivot;
      distSqd = d;
      maxDistSqd = distSqd;
    }

    const n2 = this.nn(furtherKd, target, maxDistSqd);
    nodesVisited += n2.nodesVisited;
    if (n2.distSqd < distSqd) {
      nearest = n2.nearest;
      distSqd = n2.distSqd;
    }
    return { nearest, distSqd, nodesVisited };
  }

  /**
   * Finds the nearest point in the tree to the given point.
   * It is not valid to call this function if the tree is empty.
   */
  nearest(point) {
    if (!this.root) {
      throw new Error("Tree is empty");
    }
    return this.nn(this.root, point, Infinity);
  }
}

function show(heading, tree, point) {
  const r = tree.nearest(point);
  console.log(`${heading}:`);
  console.log("Point:            " + point.toString());
  console.log("Nearest neighbor: " + r.nearest.toString());
  console.log("Distance:         " + Math.sqrt(r.distSqd).toFixed(6));
  console.log("Nodes visited:    " + r.nodesVisited);
  console.log();
}

/**
 * Recreates the Wikipedia example from the original code
 */
function testWikipedia() {
  const points = [
    new Point([2, 3]),
    new Point([5, 4]),
    new Point([9, 6]),
    new Point([4, 7]),
    new Point([8, 1]),
    new Point([7, 2])
  ];

  const tree = new KDTree(points);
  show("Wikipedia example data", tree, new Point([9, 2]));
}

// minstd generator (start 1), so every language gets the same points
let state = 1;
function randomValue() {
  state = (state * 48271) % 2147483647;
  return state / 2147483647.0;
}

/**
 * Generates random points and finds the nearest neighbor
 */
function randomPointGenerator() {
  return () => {
    const x = randomValue();
    const y = randomValue();
    const z = randomValue();
    return new Point([x, y, z]);
  };
}

function testRandom(count) {
  const rpg = randomPointGenerator();
  const tree = new KDTree(rpg, count);
  const point = rpg();
  show(`k-d tree with ${count} random 3D points`, tree, point);
}

// Main execution
try {
  testWikipedia();
  testRandom(1000);
} catch (e) {
  console.error(e.message);
}
