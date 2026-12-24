import numpy as np
def crop(im,ax,ay):
    a=im[...,3]>0;ys=np.where(a.any(1))[0];xs=np.where(a.any(0))[0];y0,y1,x0,x1=ys[0],ys[-1]+1,xs[0],xs[-1]+1;return im[y0:y1,x0:x1],int(ax-x0),int(ay-y0)
