function check=check(cluster)%实现分区合理性检查
minclient=1;maxclient=100; %每个车场最少&最多服务的客户数量,需人为设定
if length(cluster)<minclient||length(cluster)>=maxclient
    check=1;
else
    check=0;
end
end