// the ash: limbs are swept along curves, the bark is grown on them, then lit
#include <math.h>
#include <stdlib.h>
#include <string.h>
static unsigned hs(int x,int y){unsigned h=x*374761393u+y*668265263u;h=(h^(h>>13))*1274126177u;return h^(h>>16);}
static float vn(float x,float y){int i=floorf(x),j=floorf(y);float a=x-i,b=y-j;a=a*a*(3-2*a);b=b*b*(3-2*b);
#define V(p,q) ((hs(p,q)&65535)/65535.f)
return (V(i,j)*(1-a)+V(i+1,j)*a)*(1-b)+(V(i,j+1)*(1-a)+V(i+1,j+1)*a)*b;}
static float fb(float x,float y){return vn(x,y)*.55f+vn(x*2.1f+7,y*2.1f+3)*.3f+vn(x*4.3f+1,y*4.3f+9)*.15f;}
// h: height, s: along, a: across (-1..1), id. pts: x,y,r,s per point
void sweep(float*h,float*S,float*A,float*I,int W,int H,const float*p,int n,float id,float lift,float seed){
 for(int k=0;k<n;k++){float cx=p[k*4],cy=p[k*4+1],r=p[k*4+2],s=p[k*4+3];int k2=k<n-1?k+1:k,k1=k2-1;float tx=p[k2*4]-p[k1*4],ty=p[k2*4+1]-p[k1*4+1],tl=hypotf(tx,ty)+1e-6f;tx/=tl;ty/=tl;
  int R=(int)r+2;for(int y=(int)cy-R;y<=cy+R;y++)for(int x=(int)cx-R;x<=cx+R;x++){if(x<0||y<0||x>=W||y>=H)continue;float dx=x+.5f-cx,dy=y+.5f-cy,al=dx*tx+dy*ty,ac=dx*-ty+dy*tx;if(fabsf(al)>1.2f&&k>0&&k<n-1)continue;float d=sqrtf(ac*ac+(k==0||k==n-1?al*al:0));if(d>=r)continue;
   float z=sqrtf(r*r-d*d)+lift;int q=y*W+x;if(z>h[q]){h[q]=z;S[q]=s+al+seed;A[q]=ac/r;I[q]=id+(r>5?0:.5f);}}}}
void bark(float*h,const float*S,const float*A,const float*I,int W,int H,float*g){ // ridges run with the wood
 for(int i=0;i<W*H;i++){if(h[i]<=0){g[i]=0;continue;}float th=asinf(fmaxf(-1,fminf(1,A[i])));float r=h[i];float fine=(I[i]-floorf(I[i]))>.25f?1:0;float wx=fb(S[i]*.03f,th*1.3f+I[i]*3)*2.2f;
  float rd=fabsf(sinf((th*5.2f+wx*2.4f)+fb(S[i]*.05f,I[i])*3.f));rd=1-powf(1-rd,3.0f);float cr=fb(S[i]*.11f+9,th*5.f+I[i]*5);float am=fine?.3f:1.f;
  g[i]=am*(rd*2.6f+(cr-.5f)*2.4f)-(cr>.68f?am*2.4f:0);}
 for(int i=0;i<W*H;i++)if(h[i]>0)h[i]+=g[i];}
