#include "../MazeGame.h"
#include <assert.h>
#include <stdio.h>
static void quiet(SCMazeGame *g){g->ready=0;for(int i=0;i<4;i++)g->ghosts[i].wait=42;}
int main(void){
 SCMazeGame g;SCNew(&g,42);assert(SCValid(&g)&&g.lives==3&&g.remaining>150);
 int dist[SC_H][SC_W];SCDistances(9,17,dist);int cells=0;
 for(int y=0;y<SC_H;y++){assert(strlen(SCMaze[y])==SC_W);for(int x=0;x<SC_W;x++)if(SCWalk(x,y)){assert(dist[y][x]<9999);cells++;}}
 int x,y;assert(SCNeighbor(0,9,0,&x,&y)&&x==18&&y==9);assert(SCNeighbor(18,9,2,&x,&y)&&x==0);assert(!SCNeighbor(1,1,1,&x,&y));assert(!SCNeighbor(1,1,4,&x,&y));
 quiet(&g);g.x=g.px=2;g.y=g.py=1;g.dir=g.wanted=0;int before=g.remaining;int e=SCStep(&g);assert(e&SC_POWER);assert(g.power>0&&g.score==50&&g.remaining==before-1);
 SCNew(&g,1);quiet(&g);g.x=g.px=8;g.y=g.py=17;g.dir=0;g.wanted=1;SCStep(&g);assert(g.x==8&&g.y==16&&g.dir==1);
 SCNew(&g,1);quiet(&g);g.x=g.px=1;g.y=g.py=1;g.dir=g.wanted=1;g.ghosts[0].x=g.ghosts[0].px=1;g.ghosts[0].y=g.ghosts[0].py=1;g.ghosts[0].wait=0;g.dots[1][1]=0;g.remaining--;e=SCStep(&g);assert(e&SC_HIT);assert(g.lives==2&&g.ready==12&&SCValid(&g));
 SCNew(&g,1);quiet(&g);g.x=g.px=1;g.y=g.py=1;g.dir=g.wanted=1;g.ghosts[0].x=g.ghosts[0].px=1;g.ghosts[0].y=g.ghosts[0].py=1;g.ghosts[0].wait=0;g.power=20;g.dots[1][1]=0;g.remaining--;e=SCStep(&g);assert(e&SC_EAT);assert(g.score==200&&g.lives==3&&SCValid(&g));
 SCNew(&g,1);quiet(&g);g.x=g.px=2;g.y=g.py=1;g.dir=g.wanted=2;memset(g.dots,0,sizeof(g.dots));g.dots[1][3]=1;g.remaining=1;e=SCStep(&g);assert(e&SC_LEVEL);assert(g.level==2&&g.score==10&&g.remaining>150&&SCValid(&g));
 SCNew(&g,1);SCScore(&g,10000);assert(g.lives==4);SCScore(&g,10000);assert(g.lives==4);SCScore(&g,999999999);assert(g.score==999999999);
 SCNew(&g,1);g.lives=0;assert(!SCValid(&g));SCNew(&g,1);g.dots[0][0]=1;assert(!SCValid(&g));SCNew(&g,1);g.ghosts[0].dir=99;assert(!SCValid(&g));
 uint32_t rng=319;long steps=0;for(int game=0;game<1000;game++){SCNew(&g,game+1);for(int i=0;i<2500&&!g.over;i++){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;g.wanted=rng%4;SCStep(&g);assert(SCValid(&g));steps++;}}
 printf("PASS: %d connected cells, tunnel, turns, pellets, power, collisions, levels, extra life, invalid saves, %ld randomized steps\n",cells,steps);return 0;
}
