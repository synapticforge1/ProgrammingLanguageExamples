// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (print, Foundation, argument labels). See ATTRIBUTION.md.
// A stateful class that takes one number at a time.
import Foundation

class stdDev{
    
    var n:Double = 0.0
    var sum:Double = 0.0
    var sum2:Double = 0.0
    
    init(){
        
        let testData:[Double] = [2,4,4,4,5,5,7,9]
        for x in testData{
            
            let a:Double = calcSd(x)
            print("\(Int(x)), \(fmt(a))")
        }
        
    }
    
    func calcSd(_ x:Double)->Double{
        
        n += 1
        sum += x
        sum2 += x*x
        return sqrt( sum2 / n - sum*sum / n / n)
    }
    
    // 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
    func fmt(_ x:Double)->String{
        
        let s = String(format: "%.14g", x)
        return s.contains(".") || s.contains("e") ? s : s + ".0"
    }
    
}
_ = stdDev()
