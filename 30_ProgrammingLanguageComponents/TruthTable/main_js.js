// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: it ran in a browser (prompt, innerHTML); here the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop), converted to the RC code's postfix form by topostfix(), which is new, and printed with console.log in the shared format (0 and 1, " : ").
var expr,vars;
function isboolop(chr){return "&|!^".indexOf(chr)!=-1;}
function varsindexof(chr){
    var i;
    for(i=0;i<vars.length;i++){if(vars[i][0]==chr)return i;}
    return -1;
}
function prec(c){return c=="&"?3:c=="^"?2:1;}
// new: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix text the RC code evaluates
function topostfix(src){
    var out="",ops=[],i,c;
    for(i=0;i<src.length;i++){
        c=src[i];
        if(c==" ")continue;
        if(c=="(")ops.push(c);
        else if(c==")"){while(ops[ops.length-1]!="(")out+=ops.pop();ops.pop();}
        else if(isboolop(c)){
            while(ops.length&&ops[ops.length-1]!="("&&prec(ops[ops.length-1])>=prec(c))out+=ops.pop();
            ops.push(c);
        } else out+=c;
    }
    while(ops.length)out+=ops.pop();
    return out;
}
function printtruthtable(text){
    var i,str;
    expr=topostfix(text);
    vars=[];
    for(i=0;i<expr.length;i++)if(!isboolop(expr[i])&&expr[i]!="T"&&expr[i]!="F"&&varsindexof(expr[i])==-1)vars.push([expr[i],-1]);
    if(vars.length==0)return;
    str=[];
    for(i=0;i<vars.length;i++)str.push(vars[i][0]);
    console.log("\n"+str.join(" ")+" : "+text);
    vars[0][1]=false;
    truthpartfor(1);
    vars[0][1]=true;
    truthpartfor(1);
    vars[0][1]=-1;
}
function truthpartfor(index){
    if(index==vars.length){
        var str,i;
        str=[];
        for(i=0;i<index;i++)str.push(vars[i][1]?"1":"0");
        console.log(str.join(" ")+" : "+(parsebool()?"1":"0"));
        return;
    }
    vars[index][1]=false;
    truthpartfor(index+1);
    vars[index][1]=true;
    truthpartfor(index+1);
    vars[index][1]=-1;
}
function parsebool(){
    var stack,i,idx;
    stack=[];
    for(i=0;i<expr.length;i++){
        if(expr[i]=="T")stack.push(true);
        else if(expr[i]=="F")stack.push(false);
        else if((idx=varsindexof(expr[i]))!=-1)stack.push(vars[idx][1]);
        else if(isboolop(expr[i])){
            switch(expr[i]){
                case "&":stack.push(stack.pop()&stack.pop());break;
                case "|":stack.push(stack.pop()|stack.pop());break;
                case "!":stack.push(!stack.pop());break;
                case "^":stack.push(stack.pop()^stack.pop());break;
            }
        } else throw new Error("Non-conformant character "+expr[i]+" in expression. Should not be possible.");
    }
    return stack[0];
}
var input=require("fs").readFileSync(0,"utf8").split(/\r?\n/);
for(var ln=0;;ln++){
    process.stdout.write("\nBoolean expression: ");
    var text=(input[ln]||"").trim();
    if(text==="")break;
    printtruthtable(text);
}
console.log("\nThank you");
