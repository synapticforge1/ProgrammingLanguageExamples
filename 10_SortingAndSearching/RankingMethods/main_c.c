// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include<stdlib.h>
#include<stdio.h>

typedef struct{
	int score;
	char name[100];
}entry;

void ordinalRanking(entry* list,int len){
	
	int i;
	
	printf("\noRank:");
	
	for(i=0;i<len;i++)
		printf("\n  %3d, [%d, '%s']",i+1,list[i].score,list[i].name);
}

void standardRanking(entry* list,int len){
	
	int i,j=1;
	
	printf("\nscRank:");
	
	for(i=0;i<len;i++){
		printf("\n  %3d, [%d, '%s']",j,list[i].score,list[i].name);
		if(list[i+1].score<list[i].score)
			j = i+2;
	}
}

void denseRanking(entry* list,int len){
	
	int i,j=1;
	
	printf("\ndRank:");
	
	for(i=0;i<len;i++){
		printf("\n  %3d, [%d, '%s']",j,list[i].score,list[i].name);
		if(list[i+1].score<list[i].score)
			j++;
	}
}

void modifiedRanking(entry* list,int len){
	
	int i,j,count;
	
	printf("\nmcRank:");
	
	for(i=0;i<len-1;i++){
		if(list[i].score!=list[i+1].score){
			printf("\n  %3d, [%d, '%s']",i+1,list[i].score,list[i].name);
			count = 1;
			for(j=i+1;list[j].score==list[j+1].score && j<len-1;j++)
				count ++;
			for(j=0;j<count-1;j++)
				printf("\n  %3d, [%d, '%s']",i+count+1,list[i+j+1].score,list[i+j+1].name);
			i += (count-1);
		}
	}
	printf("\n  %3d, [%d, '%s']",len,list[len-1].score,list[len-1].name);
}

void fractionalRanking(entry* list,int len){
	
	int i,j,count;
	float sum = 0;
	
	printf("\nfRank:");
	
	for(i=0;i<len;i++){
		if(i==len-1 || list[i].score!=list[i+1].score)
			printf("\n  %.1f, [%d, '%s']",(float)(i+1),list[i].score,list[i].name);
		else if(list[i].score==list[i+1].score){
			sum = i;
			count = 1;
			for(j=i;list[j].score==list[j+1].score;j++){
				sum += (j+1);
				count ++;
			}
			for(j=0;j<count;j++)
				printf("\n  %.1f, [%d, '%s']",sum/count + 1,list[i+j].score,list[i+j].name);
			i += (count-1);
		}
	}
}

int main(void)
{
	/* best-first scores; the extra zero entry is a sentinel for the look-ahead reads */
	entry list[8] = {
		{44, "Solomon"}, {42, "Jason"}, {42, "Errol"}, {41, "Garry"},
		{41, "Bernard"}, {41, "Barry"}, {39, "Stephen"}, {0, ""}
	};
	int num = 7, i;

	printf("\nScores to be ranked (best first):");
	for(i=0;i<num;i++)
		printf("\n        %d %s",list[i].score,list[i].name);
	printf("\n");

	standardRanking(list,num);
	printf("\n");
	modifiedRanking(list,num);
	printf("\n");
	denseRanking(list,num);
	printf("\n");
	ordinalRanking(list,num);
	printf("\n");
	fractionalRanking(list,num);
	printf("\n");
	return 0;
}
