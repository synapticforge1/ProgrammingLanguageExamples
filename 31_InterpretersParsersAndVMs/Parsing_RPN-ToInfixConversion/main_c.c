// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (true precedence, minimal parentheses; the per-token trace of main_py, D56, comes from a small added printer). See ATTRIBUTION.md.
#include<stdlib.h>
#include<string.h>
#include<stdio.h>

char** components;
int counter = 0;

typedef struct elem{
	char data[10];
	struct elem* left;
	struct elem* right;
}node;

typedef node* tree;

int precedence(char c){
	return (c=='^')? 4:(c=='*'||c=='/')? 3:2;
}

/* 0: equal precedence, 1: oper1 binds tighter than oper2, 2: oper2 binds tighter */
int precedenceCheck(char oper1,char oper2){
	return (precedence(oper1)==precedence(oper2))? 0:(precedence(oper1)>precedence(oper2))? 1:2;
}

int isOperator(char c){
	return (c=='+'||c=='-'||c=='*'||c=='/'||c=='^');
}

void inorder(tree t){
	if(t!=NULL){
		if(t->left!=NULL && isOperator(t->left->data[0])==1 && (precedenceCheck(t->data[0],t->left->data[0])==1 || (precedenceCheck(t->data[0],t->left->data[0])==0 && t->data[0]=='^'))){
			printf("(");
			inorder(t->left);
			printf(")");
		}
		else
			inorder(t->left);
	
		if(isOperator(t->data[0])==1)
			printf(" %s ",t->data);
		else
			printf("%s",t->data);
	
		if(t->right!=NULL && isOperator(t->right->data[0])==1 && (precedenceCheck(t->data[0],t->right->data[0])==1 || (precedenceCheck(t->data[0],t->right->data[0])==0 && t->data[0]!='^'))){
			printf("(");
			inorder(t->right);
			printf(")");
		}
		else
			inorder(t->right);
	}
}

char* getNextString(){
	if(counter<0){
		printf("\nInvalid RPN !");
		exit(0);
	}
	return components[counter--];
}

tree buildTree(char* obj){
	tree t = (tree)malloc(sizeof(node));
	
	strcpy(t->data,obj);
	
	t->right = (isOperator(obj[0])==1)?buildTree(getNextString()):NULL;
	t->left = (isOperator(obj[0])==1)?buildTree(getNextString()):NULL;

	return t;
}

int checkRPN(){
	int i, operSum = 0, numberSum = 0;
	
	if(isOperator(components[counter][0])==0)
		return 0;
	
	for(i=0;i<=counter;i++)
		(isOperator(components[i][0])==1)?operSum++:numberSum++;

	return (numberSum - operSum == 1);
}

void buildStack(char* str){
	int i;
	char* token;
	
	counter = 0;
	for(i=0;str[i]!=00;i++)
		if(str[i]==' ')
			counter++;
		
	components = (char**)malloc((counter + 1)*sizeof(char*));
	
	token = strtok(str," ");
	
	i = 0;
	
	while(token!=NULL){
		components[i] = (char*)malloc((strlen(token) + 1)*sizeof(char));
		strcpy(components[i],token);
		token = strtok(NULL," ");
		i++;
	}
}

/* prints the stack after each token in main_py's format: atoms as 'x', operators as Node(right,'op',left) */
void printTrace(const char* rpn){
	char buf[100];
	char reps[16][256];
	int n = 0, i;
	char* tok;

	strcpy(buf,rpn);
	printf("TOKEN  STACK\n");
	for(tok = strtok(buf," "); tok != NULL; tok = strtok(NULL," ")){
		if(isOperator(tok[0])==1){
			char tmp[256];
			sprintf(tmp,"Node(%s,'%s',%s)",reps[n-1],tok,reps[n-2]);
			n--;
			strcpy(reps[n-1],tmp);
		}
		else{
			sprintf(reps[n],"'%s'",tok);
			n++;
		}
		printf("%-7s[",tok);
		for(i=0;i<n;i++)
			printf("%s%s",i?", ":"",reps[i]);
		printf("]\n");
	}
}

void convert(const char* rpn){
	tree t;
	char buf[100];

	strcpy(buf,rpn);
	buildStack(buf);
		
	if(checkRPN()==0){
		printf("\nInvalid RPN !");
		return;
	}
		
	printTrace(rpn);
	t = buildTree(getNextString());
		
	printf("Input:  %s\n",rpn);
	printf("Output: ");
	inorder(t);
	printf("\n");
}

int main(void){
	convert("3 4 2 * 1 5 - 2 3 ^ ^ / +");
	printf("\n");
	convert("1 2 + 3 4 + ^ 5 6 + ^");
	return 0;
}
