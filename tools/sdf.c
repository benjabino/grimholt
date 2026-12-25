// Geometry -> pixel art. Every sprite is a real 3D shape seen by one fixed camera,
// lit by one fixed sun, then snapped to small colour ramps with outlines.
#include <math.h>
#include <string.h>
#include <stdlib.h>
typedef struct{int type,mat;float blend;float inv[12];float p[6];float bc[3],br;}Prim;
typedef struct{float ramp[7][3];int pat;float ps,pa,emis,spec;}Mat;
float RIMK=1.f;float CAV=0.f;float CTR=0.f;float CRK=.17f;
static float mn(float a,float b){return a<b?a:b;}static float mx(float a,float b){return a>b?a:b;}
static float cl(float a,float l,float h){return a<l?l:a>h?h:a;}
static float len3(float x,float y,float z){return sqrtf(x*x+y*y+z*z);}
static unsigned hs(int x,int y,int z){unsigned h=x*374761393u+y*668265263u+z*2147483647u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
static float h01(int x,int y,int z){return (hs(x,y,z)&0xffff)/65535.f;}
static float vn(float x,float y,float z){int a=floorf(x),b=floorf(y),c=floorf(z);x-=a;y-=b;z-=c;x=x*x*(3-2*x);y=y*y*(3-2*y);z=z*z*(3-2*z);
 float r=0;for(int i=0;i<8;i++)r+=h01(a+(i&1),b+((i>>1)&1),c+(i>>2))*((i&1)?x:1-x)*((i&2)?y:1-y)*((i&4)?z:1-z);return r;}
static float prim(const Prim*q,float X,float Y,float Z,float*l){
 const float*m=q->inv;float x=m[0]*X+m[1]*Y+m[2]*Z+m[3],y=m[4]*X+m[5]*Y+m[6]*Z+m[7],z=m[8]*X+m[9]*Y+m[10]*Z+m[11];l[0]=x;l[1]=y;l[2]=z;const float*p=q->p;
 switch(q->type){
 case 0:{float k0=len3(x/p[0],y/p[1],z/p[2]),k1=len3(x/(p[0]*p[0]),y/(p[1]*p[1]),z/(p[2]*p[2]));return k1<1e-6f?-mn(p[0],mn(p[1],p[2])):k0*(k0-1)/k1;}
 case 1:{float a=fabsf(x)-p[0]+p[3],b=fabsf(y)-p[1]+p[3],c=fabsf(z)-p[2]+p[3];return len3(mx(a,0),mx(b,0),mx(c,0))+mn(mx(a,mx(b,c)),0)-p[3];}
 case 2:{/*rounded cone r1 at 0, r2 at y=h*/float r1=p[0],r2=p[1],h=p[2];float qx=sqrtf(x*x+z*z);float b=(r1-r2)/h,a=sqrtf(mx(1-b*b,0));float k=-qx*b+y*a;if(k<0)return sqrtf(qx*qx+y*y)-r1;if(k>a*h)return sqrtf(qx*qx+(y-h)*(y-h))-r2;return qx*a+y*b-r1;}
 case 3:{float a=sqrtf(x*x+z*z)-p[0]+p[2],b=fabsf(y)-p[1]+p[2];return mn(mx(a,b),0)+sqrtf(mx(a,0)*mx(a,0)+mx(b,0)*mx(b,0))-p[2];}
 case 4:{/*frustum r1 bottom r2 top, 0..h, p3 sides(0 round)*/float r;if(p[3]>2){float an=atan2f(z,x),s=6.2831853f/p[3];an=an-s*floorf(an/s+.5f);r=sqrtf(x*x+z*z)*cosf(an)/cosf(s*.5f)*cosf(s*.5f);}else r=sqrtf(x*x+z*z);
   float t=(p[0]-p[1])/p[2],c=1/sqrtf(1+t*t);return mx((r-(p[0]-t*y))*c,mx(-y,y-p[2]));}
 case 5:{/*gable: half w, h, half d, ridge along z*/float c=p[1]/sqrtf(p[0]*p[0]+p[1]*p[1]),s=p[0]/sqrtf(p[0]*p[0]+p[1]*p[1]);float d=fabsf(x)*c+(y-p[1])*s;return mx(mx(d,-y),fabsf(z)-p[2]);}
 case 6:{float a=sqrtf(x*x+z*z)-p[0];return sqrtf(a*a+y*y)-p[1];}
 case 7:{/*hip roof half w, h, half d, flat top fraction*/float cx=p[1]/sqrtf(p[0]*p[0]+p[1]*p[1]),sx=p[0]/sqrtf(p[0]*p[0]+p[1]*p[1]);float cz=p[1]/sqrtf(p[2]*p[2]*0+p[0]*p[0]+p[1]*p[1]),sz=sx;float d=fabsf(x)*cx+(y-p[1])*sx,e=(fabsf(z)-(p[2]-p[0]))*cz+(y-p[1])*sz;return mx(mx(d,e),mx(-y,y-p[1]*p[3]));}
 case 8:{/*crystal: r, up, down, sides*/float an=atan2f(z,x),s=6.2831853f/p[3];an=an-s*floorf(an/s+.5f);float r=sqrtf(x*x+z*z)*cosf(an);float h=y>0?p[1]:p[2];float n=sqrtf(h*h+p[0]*p[0]);return (r*h+fabsf(y)*p[0]-p[0]*h)/n;}
 case 9:{/*gable shell (roof slabs): half w,h,half d,thick*/float L=sqrtf(p[0]*p[0]+p[1]*p[1]),c=p[1]/L,s=p[0]/L;float ax=fabsf(x);float d=ax*c+(y-p[1])*s;float al=ax*s-(y-p[1])*c;return mx(mx(d,-d-p[3]),mx(al-L,fabsf(z)-p[2]));}
 case 10:{/*blade: half w, length, half thick, tip*/float w=p[0]*mn(1,(p[1]-y)/p[3]);float n=1/sqrtf(1+(p[2]/p[0])*(p[2]/p[0]));return mx((fabsf(z)-p[2]*(1-fabsf(x)/mx(w,.01f)))*n,mx(fabsf(x)-w,mx(-y,y-p[1])));}
 case 11:{/*arc: torus piece R r half-angle*/float an=atan2f(x,y);float a=sqrtf(x*x+y*y);if(fabsf(an)>p[2]){float ex=sinf(p[2])*p[0],ey=cosf(p[2])*p[0];return len3(fabsf(x)-ex,y-ey,z)-p[1]*p[3];}float r=p[1]*(p[3]+(1-p[3])*cosf(an/p[2]*1.5708f));return sqrtf((a-p[0])*(a-p[0])+z*z)-r;}
 case 12:{/*hanging cloth: half width top, bottom, length, fold depth, phase, tear*/float t=cl(-y/p[2],0,1);float w=p[0]+(p[1]-p[0])*t;float u=x/w;float zf=p[3]*(.30f+t)*(sinf(u*5.3f+p[4]+t*.9f)+.35f*sinf(u*11.f+p[4]*1.7f))-p[3]*1.6f*(1-u*u);float hem=p[2]*(1-p[5]*.20f*vn(x*3.4f/p[0]+7,p[4]*0+3,2)-p[5]*.05f*vn(x*11.f/p[0],1,9));float d=(fabsf(z-zf)-.10f*p[3]-.35f)*.60f;return mx(d,mx(mx(fabsf(x)-w,y),-y-hem)*.8f);}
 }return 1e9;}
static float cell(float x,float y,float z,float*id){float b=9,b2=9;int X=floorf(x),Y=floorf(y),Z=floorf(z);for(int i=-1;i<2;i++)for(int j=-1;j<2;j++)for(int k=-1;k<2;k++){float dx=X+i+h01(X+i,Y+j,Z+k)-x,dy=Y+j+h01(X+i+77,Y+j,Z+k)-y,dz=Z+k+h01(X+i,Y+j+55,Z+k)-z;float d=len3(dx,dy,dz);if(d<b){b2=b;b=d;*id=h01(X+i+9,Y+j,Z+k);}else if(d<b2)b2=d;}return b2-b;}
static float map(const Prim*P,int n,float x,float y,float z,int*id,float*lp){float d=1e9;float l[3];for(int i=0;i<n;i++){float bx=x-P[i].bc[0],by=y-P[i].bc[1],bz=z-P[i].bc[2];float bd=len3(bx,by,bz)-P[i].br;if(bd>d+P[i].blend)continue;
  float e=prim(P+i,x,y,z,l);float k=P[i].blend;if(e<d){if(id)*id=i;if(lp)memcpy(lp,l,12);}
  if(k>0&&d<1e8){float h=mx(k-fabsf(d-e),0)/k;d=mn(d,e)-h*h*k*.25f;}else d=mn(d,e);}return d;}
// the same distance, asked only of the pieces that could matter
static float mapL(const Prim*const*Q,const Prim*P,int n,float x,float y,float z,int*id,float*lp){float d=1e9;float l[3];for(int i=0;i<n;i++){float bx=x-Q[i]->bc[0],by=y-Q[i]->bc[1],bz=z-Q[i]->bc[2];float bd=len3(bx,by,bz)-Q[i]->br;if(bd>d+Q[i]->blend)continue;
  float e=prim(Q[i],x,y,z,l);float k=Q[i]->blend;if(e<d){if(id)*id=(int)(Q[i]-P);if(lp)memcpy(lp,l,12);}
  if(k>0&&d<1e8){float h=mx(k-fabsf(d-e),0)/k;d=mn(d,e)-h*h*k*.25f;}else d=mn(d,e);}return d;}
static float pattern(const Mat*m,const float*l,const float*n){float s=m->ps,x=l[0]/s,y=l[1]/s,z=l[2]/s;float ax=fabsf(n[0]),ay=fabsf(n[1]),az=fabsf(n[2]);float u,v;if(ay>ax&&ay>az){u=x;v=z;}else if(ax>az){u=z;v=y;}else{u=x;v=y;}
 switch(m->pat){
 case 1:{int c=floorf(u);float f=u-c;return (f<.22f?-1.f:0)+(h01(c,3,1)-.5f)*.6f+(vn(u*3,v*.5f,c)-.5f)*.5f;}
 case 2:{int r=floorf(v*1.6f);float fu=u*.9f+(r&1)*.5f;int c=floorf(fu);float f=fu-c,g=v*1.6f-r;return ((f<.14f||g<.2f)?-1.f:0)+(h01(c,r,5)-.5f)*.9f;}
 case 3:{float vv=v;int r=floorf(vv);float fu=u+(r&1)*.5f;int c=floorf(fu);float f=fu-c,g=vv-r;return (g<.28f?-1.1f:g>.75f?.35f:0)+(f<.16f?-.6f:0)+(h01(c,r,9)-.5f)*.7f;}
 case 4:{float b=9,b2=9;int bi=0;int X=floorf(x),Y=floorf(y),Z=floorf(z);for(int i=-1;i<2;i++)for(int j=-1;j<2;j++)for(int k=-1;k<2;k++){float dx=X+i+h01(X+i,Y+j,Z+k)-x,dy=Y+j+h01(X+i+77,Y+j,Z+k)-y,dz=Z+k+h01(X+i,Y+j+55,Z+k)-z;float d=len3(dx,dy,dz);if(d<b){b2=b;b=d;bi=hs(X+i,Y+j,Z+k)&255;}else if(d<b2)b2=d;}return (b2-b<.14f?-1.f:0)+(bi/255.f-.5f)*.9f;}
 case 5:{float a=vn(x,y,z),b=vn(x*2.3f+9,y*2.3f,z*2.3f);return (a-.5f)*2.2f+(b-.5f)*1.6f;}
 case 6:{float a=vn(u*2.6f,v*.35f,3);return (a-.5f)*2.f;}
 case 7:return (vn(x*1.4f,y*1.4f,z*1.4f)-.5f)*1.5f;
 case 8:{float a=vn(x*.7f,y*.7f,z*.7f);return (a>.6f?1.f:a<.35f?-.8f:0);}
 case 9:{int c=floorf(v);float f=v-c;return (f<.25f?-1.f:f>.7f?.3f:0)+(vn(u*.6f,c*7,1)-.5f)*.6f;}
 case 10:{float a=fabsf(vn(x,y,z)-.5f);return a<.045f?9.f:(vn(x*2,y*2,z*2)-.5f);}
 case 11:{/*broken rock: chips and tilted beds, no drawn lines*/float id=0;float e=cell(x,y*1.3f+x*.22f,z,&id);float bed=vn(x*.35f,y*2.6f+x*.55f+z*.2f,z*.35f)-.5f;return (id-.5f)*1.7f+(e<.10f?-.9f:e<.2f?.35f:0)+bed*1.5f+(vn(x*3.1f,y*3.1f,z*3.1f)-.5f)*.9f;}
 case 13:{/*cooled lava: plates of crust with the fire showing in the seams, as on his floor*/float id=0;float e=cell(x+vn(x*2.f,y*2.f,z*2.f)*.35f,y,z,&id);float m=vn(x*.5f+3,y*.5f,z*.5f);return e<CRK*mx(m-CRK*.2f-.366f+.0f,0)?9.f:(e<.15f?-1.5f:0)+(id-.5f)*1.1f+(vn(x*3.2f,y*3.2f,z*3.2f)-.5f)*1.3f;}
 case 12:{/*old ice: pale fractures, deep bands*/float id=0;float e=cell(x*.9f,y*.7f,z*.9f,&id);return (e<.07f?1.7f:0)+(id-.5f)*.9f+(vn(x*.5f,y*1.3f,z*.5f)-.5f)*1.9f;}
 }return 0;}
static const float BA[16]={0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5};
// out: rgba W*H
float*ZB=0; // where to leave how far away everything is
void render(const Prim*P0,int n0,const Mat*M,int W,int H,float axp,float ayp,float pitch,float scale,int outline,unsigned char*out,int shadow){
 Prim*P=malloc(sizeof(Prim)*(n0+1));memcpy(P,P0,sizeof(Prim)*n0);int n=n0;
 float cp=cosf(pitch),sp=sinf(pitch);float L[3]={-.52f,.70f,.49f};{float k=len3(L[0],L[1],L[2]);for(int i=0;i<3;i++)L[i]/=k;}
 const Prim**QA=malloc(sizeof(void*)*(n+1)),**QB=malloc(sizeof(void*)*(n+1)),**QC=malloc(sizeof(void*)*(n+1));float*SX=malloc(4*(n+1)),*SY=malloc(4*(n+1));for(int i=0;i<n;i++){SX[i]=P[i].bc[0];SY[i]=P[i].bc[1]*cp-P[i].bc[2]*sp;}
 int*mid=malloc(4*W*H);float*T=malloc(4*W*H),*D=malloc(4*W*H),*RM=malloc(4*W*H);
 for(int py=0;py<H;py++)for(int px=0;px<W;px++){int hit=0;int ids[4],prs[4];float ts[4],ds[4],rs_[4]={0,0,0,0};int na=0;{float sx=(px+.5f-axp)/scale,sy=(ayp-(py+.5f))/scale;for(int i=0;i<n;i++){float dx=sx-SX[i],dy=sy-SY[i],rr=P[i].br+P[i].blend+.6f;if(dx*dx+dy*dy<rr*rr)QA[na++]=P+i;}}if(!na){mid[py*W+px]=-1;continue;}
  for(int s=0;s<4;s++){float sx=(px+.25f+.5f*(s&1)-axp)/scale,sy=(ayp-(py+.25f+.5f*(s>>1)))/scale;float ox=sx,oy=cp*sy+sp*220,oz=-sp*sy+cp*220;float t=0;int id=-1;float lp[3];ids[s]=-1;
   for(int k=0;k<110;k++){float d=mapL(QA,P,na,ox,oy-sp*t,oz-cp*t,&id,lp);if(d<.04f){ids[s]=P[id].mat;break;}t+=d*.85f;if(t>440)break;}
   if(ids[s]<0)continue;hit++;float x=ox,y=oy-sp*t,z=oz-cp*t;ds[s]=t;prs[s]=id;const Mat*m=M+ids[s];int nb=0;for(int i=0;i<n;i++){float dx=x-P[i].bc[0],dy=y-P[i].bc[1],dz=z-P[i].bc[2],rr=P[i].br+P[i].blend+7.f;if(dx*dx+dy*dy+dz*dz<rr*rr)QB[nb++]=P+i;}float e=.12f;float N[3]={mapL(QB,P,nb,x+e,y,z,0,0)-mapL(QB,P,nb,x-e,y,z,0,0),mapL(QB,P,nb,x,y+e,z,0,0)-mapL(QB,P,nb,x,y-e,z,0,0),mapL(QB,P,nb,x,y,z+e,0,0)-mapL(QB,P,nb,x,y,z-e,0,0)};float nl=len3(N[0],N[1],N[2])+1e-9f;for(int i=0;i<3;i++)N[i]/=nl;
   float dif=N[0]*L[0]+N[1]*L[1]+N[2]*L[2];float sh=1;if(dif>0){int nc=0;for(int i=0;i<n;i++){float vx=P[i].bc[0]-x,vy=P[i].bc[1]-y,vz=P[i].bc[2]-z;float tq=vx*L[0]+vy*L[1]+vz*L[2];float rr=P[i].br+P[i].blend+1.5f;if(tq<-rr)continue;rr+=mx(tq,0)*.2f;if(vx*vx+vy*vy+vz*vz-tq*tq<rr*rr)QC[nc++]=P+i;}float tt=.8f;for(int k=0;k<28;k++){float d=mapL(QC,P,nc,x+N[0]*.4f+L[0]*tt,y+N[1]*.4f+L[1]*tt,z+N[2]*.4f+L[2]*tt,0,0);if(d<.05f){sh=.0f;break;}sh=mn(sh,5*d/tt);tt+=mx(d,.3f);if(tt>70)break;}}
   float ao=0,w=1;for(int k=1;k<=4;k++){float q=k*1.1f;ao+=w*(q-mapL(QB,P,nb,x+N[0]*q,y+N[1]*q,z+N[2]*q,0,0));w*=.6f;}ao=cl(1-ao*.22f,.25f,1);
   // edges worn bright, creases full of dirt: how the surface bends right here
   float cvx=0,ccv=0;if(CAV>0&&m->emis<.5f){float r=1.05f/(scale>1.5f?1.35f:1.f);float t1[3];if(fabsf(N[1])<.9f){t1[0]=N[2];t1[1]=0;t1[2]=-N[0];}else{t1[0]=0;t1[1]=-N[2];t1[2]=N[1];}float tl=len3(t1[0],t1[1],t1[2])+1e-6f;for(int i=0;i<3;i++)t1[i]/=tl;float t2[3]={N[1]*t1[2]-N[2]*t1[1],N[2]*t1[0]-N[0]*t1[2],N[0]*t1[1]-N[1]*t1[0]};
    float cu=0;for(int k=0;k<4;k++){float*q=k<2?t1:t2;float g=(k&1)?r:-r;float dd=mapL(QB,P,nb,x+q[0]*g,y+q[1]*g,z+q[2]*g,0,0);if(dd<0)ccv+=mn(-dd/r,.8f);cu+=dd;}cu/=4*r;cvx=cl((cu-.17f)*3.2f,0,1);ccv=cl(ccv*.75f,0,1);}
   float v=outline==2?(.045f+.17f*ao*ao+.07f*N[1]+.10f*mx(N[0]*.75f+N[1]*.2f-N[2]*.35f,0)+.70f*mx(dif,0)*(.12f+.88f*sh)*(.55f+.45f*ao)+(vn(x*1.7f,y*1.7f,z*1.7f)-.5f)*.10f):.17f+.20f*ao+.08f*N[1]+.42f*mx(dif,0)*(.25f+.75f*sh)*(.6f+.4f*ao);if(y<3)v-=.05f*mn(3-y,3)/3;if(shadow>0&&y<shadow)v*=.34f+.66f*mx(y,0)/shadow;
   // glint
   if(m->spec>0){float hx=L[0],hy=L[1]+sp,hz=L[2]+cp;float k=len3(hx,hy,hz);float q=mx((N[0]*hx+N[1]*hy+N[2]*hz)/k,0);v+=outline==2?m->spec*(powf(q,46)*1.25f+powf(q,9)*.16f)*(.15f+.85f*sh):m->spec*powf(q,22)*(.3f+.7f*sh);}
   float rm=0;if(outline==2){float nv=N[1]*sp+N[2]*cp;float bk=mx(0,N[0]*.62f+N[1]*.30f-N[2]*.45f);rm=powf(mx(0,1-nv),2.4f)*bk*1.5f*RIMK;}rs_[s]=rm;
   float ln[3];const float*im=P[id].inv;for(int i=0;i<3;i++)ln[i]=im[i*4]*N[0]+im[i*4+1]*N[1]+im[i*4+2]*N[2];
   v=v*(1-CAV*.62f*ccv)+CAV*cvx*(.05f+.16f*(m->spec>.3f?1:0)+.10f*mx(dif,0))*(.35f+.65f*ao);
   if(m->pat){float a=pattern(m,lp,ln);if(a>5){if(m->emis>0||outline!=2)v=2;else v*=.45f;}else v+=m->pa*a*.16f;}
   if(m->emis>0)v=mx(v,0)*(1-m->emis)+m->emis*(.42f+.40f*mx(N[2]*cp+N[1]*sp,0))+.05f;
   if(CTR>0&&m->emis<.5f&&v<1.9f){float k=cl(v,0,1);v=v*(1-CTR)+CTR*(k*k*(3-2*k)*1.06f-.012f);}
   ts[s]=v;}
  int o=py*W+px;mid[o]=-1;if(hit<2)continue;int best=-1,bc=0;for(int s=0;s<4;s++)if(ids[s]>=0){int c=0;for(int q=0;q<4;q++)c+=ids[q]==ids[s];if(c>bc){bc=c;best=s;}}
  float a=0,b=0,rr=0;int c=0;for(int s=0;s<4;s++)if(ids[s]==ids[best]){a+=ts[s];b+=ds[s];rr+=rs_[s];c++;}RM[o]=rr/c;mid[o]=ids[best];T[o]=a/c;D[o]=b/c;}
 memset(out,0,W*H*4);if(ZB)for(int o=0;o<W*H;o++)ZB[o]=mid[o]>=0?D[o]:1e9f;
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){int o=y*W+x;if(mid[o]>=0){const Mat*m=M+mid[o];float v=T[o];int q;
   if(v>=1.9f)q=6;else{float d=(BA[(y&3)*4+(x&3)]/16.f-.47f)*.45f;q=(int)floorf(v*6.2f+d+.1f);}
   if(outline==2){float g=(BA[(y&3)*4+(x&3)]/16.f-.47f)*.22f;float w=v>=1.9f?6.f:cl(floorf(v*15.f+g+.5f)/15.f*6.3f,0,6);int i0=(int)w;if(i0>5)i0=5;float f=w-i0;int ed=0;if(m->emis<.5f){int X[4]={1,-1,0,0},Y[4]={0,0,1,-1};for(int k=0;k<4;k++){int a=x+X[k],b=y+Y[k];if(a<0||b<0||a>=W||b>=H)continue;int p=b*W+a;if(mid[p]>=0&&D[o]-D[p]>4.f)ed=1;}}
     for(int k=0;k<3;k++)out[o*4+k]=(unsigned char)(cl((m->ramp[i0][k]*(1-f)+m->ramp[i0+1][k]*f)*(ed?.62f:1)+(m->emis<.5f?mn(RM[o],1.f)*(k==0?.20f:k==1?.25f:.34f):0),0,1)*255+.5f);out[o*4+3]=255;continue;}
   int dx[4]={1,-1,0,0},dy[4]={0,0,1,-1};int edge=0;for(int k=0;k<4;k++){int X=x+dx[k],Y=y+dy[k];if(X<0||Y<0||X>=W||Y>=H)continue;int p=Y*W+X;if(mid[p]>=0&&D[o]-D[p]>3.2f/ scale)edge=mx(edge,D[o]-D[p]>7?2:1);}
   if(m->emis<.5f)q-=edge;q=q<0?0:q>6?6:q;if(m->emis<=0&&q>5&&m->spec<=0)q=5;for(int k=0;k<3;k++)out[o*4+k]=(unsigned char)(cl(m->ramp[q][k],0,1)*255+.5f);out[o*4+3]=255;}
  else if(outline==1){int b=-1;int dx[4]={0,1,-1,0},dy[4]={-1,0,0,1};for(int k=0;k<4;k++){int X=x+dx[k],Y=y+dy[k];if(X<0||Y<0||X>=W||Y>=H)continue;int p=Y*W+X;if(mid[p]>=0){b=mid[p];}}if(b>=0){const Mat*m=M+b;for(int k=0;k<3;k++){float c0=m->ramp[0][k]*.5f;float ink[3]={.07f,.05f,.13f};out[o*4+k]=(unsigned char)(cl(c0*.45f+ink[k]*.55f,0,1)*255);}out[o*4+3]=255;}}}
 free(QA);free(QB);free(QC);free(SX);free(SY);free(RM);free(mid);free(T);free(D);free(P);}
