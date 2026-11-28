#ifndef SELECTCHOMP_MAZE_GAME_H
#define SELECTCHOMP_MAZE_GAME_H
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#define SC_W 19
#define SC_H 21
#define SC_TUNNEL 9
#define SC_MAGIC 0x53434d31u
static const char *const SCMaze[SC_H]={
"###################",
"#o.......#.......o#",
"#.##.###.#.###.##.#",
"#.................#",
"#.##.#.#####.#.##.#",
"#....#...#...#....#",
"####.###.#.###.####",
"#....#.......#....#",
"#.##.#.##.##.#.##.#",
".....#.......#.....",
"####.#.##.##.#.####",
"#........#........#",
"#.##.###.#.###.##.#",
"#..#...........#..#",
"##.#.#.#####.#.#.##",
"#....#...#...#....#",
"#.######.#.######.#",
"#.................#",
"#.##.###.#.###.##.#",
"#o.......#.......o#",
"###################"};
enum{SC_DOT=1,SC_POWER=2,SC_EAT=4,SC_HIT=8,SC_LEVEL=16,SC_OVER=32};
typedef struct{int x,y,px,py,dir,wait;} SCGhost;
typedef struct{
 uint32_t magic,rng;uint8_t dots[SC_H][SC_W];
 int x,y,px,py,dir,wanted,score,lives,level,remaining,power,chain,ready,tick,over,extra;
 SCGhost ghosts[4];
} SCMazeGame;
static const int SCDX[4]={-1,0,1,0},SCDY[4]={0,-1,0,1};
static inline int SCWalk(int x,int y){return x>=0&&x<SC_W&&y>=0&&y<SC_H&&SCMaze[y][x]!='#';}
static inline int SCNeighbor(int x,int y,int d,int *nx,int *ny){
 if(d<0||d>3){return 0;}
 int a=x+SCDX[d],b=y+SCDY[d];
 if(b==SC_TUNNEL){if(a<0)a=SC_W-1;else if(a>=SC_W)a=0;}
 if(!SCWalk(a,b)){return 0;}
 *nx=a;*ny=b;return 1;
}
static inline uint32_t SCRandom(SCMazeGame *g){uint32_t x=g->rng?g->rng:1;x^=x<<13;x^=x>>17;x^=x<<5;return g->rng=x;}
static inline void SCScore(SCMazeGame *g,int n){
 if(n<0){return;}
 g->score=g->score>999999999-n?999999999:g->score+n;
 if(!g->extra&&g->score>=10000){g->extra=1;if(g->lives<5)g->lives++;}
}
static inline void SCPositions(SCMazeGame *g){
 g->x=g->px=9;g->y=g->py=17;g->dir=g->wanted=0;g->power=g->chain=0;g->ready=12;
 const int xs[4]={9,8,10,9},ys[4]={9,9,9,7};
 for(int i=0;i<4;i++){SCGhost *v=&g->ghosts[i];v->x=v->px=xs[i];v->y=v->py=ys[i];v->dir=i;v->wait=6+i*12;}
}
static inline void SCFill(SCMazeGame *g){
 g->remaining=0;g->tick=0;
 for(int y=0;y<SC_H;y++)for(int x=0;x<SC_W;x++){g->dots[y][x]=SCWalk(x,y)?(SCMaze[y][x]=='o'?2:1):0;g->remaining+=g->dots[y][x]!=0;}
 const int xs[5]={9,9,8,10,9},ys[5]={17,9,9,9,7};
 for(int i=0;i<5;i++)if(g->dots[ys[i]][xs[i]]){g->dots[ys[i]][xs[i]]=0;g->remaining--;}
 SCPositions(g);
}
static inline void SCNew(SCMazeGame *g,uint32_t seed){memset(g,0,sizeof(*g));g->magic=SC_MAGIC;g->rng=seed?seed:1;g->lives=3;g->level=1;SCFill(g);}
static inline double SCInterval(const SCMazeGame *g){double s=.130-(g->level-1)*.002;return s<.090?.090:s;}
static inline void SCDistances(int tx,int ty,int dist[SC_H][SC_W]){
 int best=9999,sx=1,sy=1;
 for(int y=0;y<SC_H;y++)for(int x=0;x<SC_W;x++){dist[y][x]=9999;if(SCWalk(x,y)){int n=abs(x-tx)+abs(y-ty);if(n<best){best=n;sx=x;sy=y;}}}
 int qx[SC_W*SC_H],qy[SC_W*SC_H],head=0,tail=1;qx[0]=sx;qy[0]=sy;dist[sy][sx]=0;
 while(head<tail){int x=qx[head],y=qy[head++];for(int d=0;d<4;d++){int nx,ny;if(SCNeighbor(x,y,d,&nx,&ny)&&dist[ny][nx]==9999){dist[ny][nx]=dist[y][x]+1;qx[tail]=nx;qy[tail++]=ny;}}}
}
static inline int SCCollide(SCMazeGame *g,int i){
 SCGhost *v=&g->ghosts[i];if(v->wait>0)return 0;
 if(!((g->x==v->x&&g->y==v->y)||(g->x==v->px&&g->y==v->py&&g->px==v->x&&g->py==v->y)))return 0;
 if(g->power){int award=200<<(g->chain<3?g->chain:3);g->chain++;SCScore(g,award);v->x=v->px=9;v->y=v->py=9;v->wait=20;return SC_EAT;}
 g->lives--;if(g->lives<=0){g->over=1;return SC_HIT|SC_OVER;}SCPositions(g);return SC_HIT;
}
static inline int SCStep(SCMazeGame *g){
 if(g->over)return 0;
 g->px=g->x;g->py=g->y;for(int i=0;i<4;i++){g->ghosts[i].px=g->ghosts[i].x;g->ghosts[i].py=g->ghosts[i].y;}
 if(g->ready>0){g->ready--;return 0;}
 int events=0,nx,ny;g->tick++;if(g->tick>60000000)g->tick=1;if(g->power>0)g->power--;
 if(SCNeighbor(g->x,g->y,g->wanted,&nx,&ny))g->dir=g->wanted;
 if(SCNeighbor(g->x,g->y,g->dir,&nx,&ny)){g->x=nx;g->y=ny;}
 int dot=g->dots[g->y][g->x];if(dot){g->dots[g->y][g->x]=0;g->remaining--;SCScore(g,dot==2?50:10);events|=dot==2?SC_POWER:SC_DOT;if(dot==2){g->power=58-g->level;if(g->power<24)g->power=24;g->chain=0;}}
 for(int i=0;i<4;i++){int e=SCCollide(g,i);events|=e;if(e&SC_HIT)return events;}
 if(!g->remaining){if(g->level<99)g->level++;SCFill(g);return events|SC_LEVEL;}
 for(int i=0;i<4;i++){
  SCGhost *v=&g->ghosts[i];if(v->wait>0){v->wait--;continue;}
  if(g->power?(g->tick%2==0):((g->tick+i)%5==0))continue;
  int tx=g->x,ty=g->y;int scatter=(g->tick%180)<36;
  if(scatter||(i==3&&abs(v->x-g->x)+abs(v->y-g->y)<6)){tx=(i==0||i==3)?1:17;ty=i<2?1:19;}
  else if(i==1){tx+=SCDX[g->dir]*3;ty+=SCDY[g->dir]*3;}
  else if(i==2){tx+=SCDX[g->dir]*2+(g->x-g->ghosts[0].x)/2;ty+=SCDY[g->dir]*2;}
  int distances[SC_H][SC_W];SCDistances(g->power?g->x:tx,g->power?g->y:ty,distances);
  int choices[4],count=0,reverse=(v->dir+2)%4;
  for(int d=0;d<4;d++)if(d!=reverse&&SCNeighbor(v->x,v->y,d,&nx,&ny))choices[count++]=d;
  if(!count&&SCNeighbor(v->x,v->y,reverse,&nx,&ny))choices[count++]=reverse;
  int chosen=-1,best=g->power?-1:99999;
  for(int k=0;k<count;k++){int d=choices[k];SCNeighbor(v->x,v->y,d,&nx,&ny);int score=distances[ny][nx]*8+(int)(SCRandom(g)%5);if(g->power?score>best:score<best){best=score;chosen=d;}}
  if(chosen>=0&&SCNeighbor(v->x,v->y,chosen,&nx,&ny)){v->x=nx;v->y=ny;v->dir=chosen;}
  int e=SCCollide(g,i);events|=e;if(e&SC_HIT)return events;
 }
 return events;
}
static inline int SCValid(const SCMazeGame *g){
 if(g->magic!=SC_MAGIC||!g->rng||!SCWalk(g->x,g->y)||!SCWalk(g->px,g->py)||g->dir<0||g->dir>3||g->wanted<0||g->wanted>3)return 0;
 if(g->score<0||g->score>999999999||g->lives<0||g->lives>5||g->level<1||g->level>99||g->power<0||g->power>58||g->chain<0||g->chain>100||g->ready<0||g->ready>12||g->tick<0||g->tick>60000000||g->over<0||g->over>1||g->extra<0||g->extra>1)return 0;
 if((g->lives==0)!=!!g->over)return 0;
 int dots=0;for(int y=0;y<SC_H;y++)for(int x=0;x<SC_W;x++){if(g->dots[y][x]>2||(!SCWalk(x,y)&&g->dots[y][x]))return 0;dots+=g->dots[y][x]!=0;}
 if(dots!=g->remaining)return 0;
 for(int i=0;i<4;i++){const SCGhost *v=&g->ghosts[i];if(!SCWalk(v->x,v->y)||!SCWalk(v->px,v->py)||v->dir<0||v->dir>3||v->wait<0||v->wait>42)return 0;}
 return 1;
}
#endif
