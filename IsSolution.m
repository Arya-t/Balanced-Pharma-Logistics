function flag=IsSolution(client)
flag=1;
for i=2:length(client)
    client(i).at=client(1).bs+wastetime(client(1),client(i));
    if client(i).at>client(i).l %大于最晚要求抵达时间，则生成的路径方案无效
        flag=0;
        return
    end
end    
end
