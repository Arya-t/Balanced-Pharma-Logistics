function products=changepost(products)
    up=0;
    down=0;
    while up==down
        up= round(1+(length(products)-1)*rand);
        down= round(1+(length(products)-1)*rand);
    end
    if down>up
        t=up;up=down;down=t;
    end
    l=products(down:up);
    products(down:up)=fliplr(l);
    
%    for k=0:ceil((up-down)/2)-1
%    tmp=products(down+k);
%    products(down+k)=products(up-k);
%    products(up-k)=tmp;
%    end
end