class Narcissistics{
    constructor(maxlen){
        this.max_len = maxlen;
        this.power = new Array(10).fill(0);
        this.dsum = new Array(this.max_len + 1).fill(0);
        this.count = new Array(10).fill(0);
        this.len = 0;
        this.ord0 = '0'.charCodeAt();
    }
    
 
    check_perm(out = new Array(10).fill(0)){
        let i = 0
        for (i = 0; i < 10; i++){
            out[i] = 0
        }
        let s = this.dsum[0].toString()
        let d = 0
        for (d in s){
            let c = d.charCodeAt() - this.ord0
            out[c] += 1
            if (out[c] > this.count[c]){
                return
            }
        }
        if (s.length == this.len){
            console.log(this.dsum[0]);
        }
    }

    narc2(pos, d){
        if (! pos){
            this.check_perm();
            return;
        }
        while (true){
            this.dsum[pos - 1] = this.dsum[pos] + this.power[d];
            this.count[d] += 1;
            this.narc2(pos - 1, d);
            this.count[d] -= 1;
            if (d == 0){
                break;
            }
            d -= 1
        }
    }

    show(n){
        this.len = n;
        let i = 0 
        for (i =0; i < this.power.length; i++){
            this.power[i] = i ** n;
        }
        this.dsum[n] = 0;
        console.log("length %d:" % n);
        this.narc2(n, 9);
    }
}

function main(){
    let narc = new Narcissistics(7);
    let i = 0
    for (i = 0; i < narc.max_len + 1; i++){
        narc.show(i)
    }
}
main()