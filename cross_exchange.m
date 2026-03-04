function [flag,vehicle1,vehicle2]=cross_exchange(vehicle1,vehicle2,nsubmax)
Picross=0.1;
%随机生成长度不超过nsubmax和路径服务顾客数的2个子路径长度，分别从两条路径中截取满足子路径长度的子路径，如果满足容积约束就交换，flag=1；否则flag=0
flag=1;
%确定子路径长度,最大长度为min(nsubmax,length(vehicle.client)-2) 
nsub1=floor((min(nsubmax,length(vehicle1.client)-2)+0.99999)*rand);%子路径长度，在0到min(nsubmax,length(vehicle.client)-2)之间，floor为向下取整，X = rand 返回一个在区间 (0,1) 内均匀分布的随机数。
if nsub1~=0
    i1=2+floor( (length(vehicle1.client)-nsub1-2 +0.99999)*rand);%子路径初始位置，在2到length(vehicle1.client)-nsub1之间，第一个客户也可能成为子路径的起点
    sub1=vehicle1.client(i1:i1+nsub1-1); %最终的第一条子路径
else
    i1=2+floor((length(vehicle1.client)-2+0.99999)*rand);%2到(length(vehicle1.client)
    sub1=[];
end
nsub2=floor((min(nsubmax,length(vehicle2.client)-2)+0.99999)*rand);
if nsub2~=0
    i2=2+floor( (length(vehicle2.client)-2-nsub2 +0.99999)*rand);
    sub2=vehicle2.client(i2:i2+nsub2-1);
else
    i2=2+floor((length(vehicle2.client)-2+0.99999)*rand);
    sub2=[]; %最终的第二条子路径，两条子路径的长度不一定相等
end
%选取icross的概率，即对子路径的车辆访问顺序进行颠倒
if rand < Picross
    temp=sub1;
    sub1 = fliplr(temp);
end
if rand < Picross
    temp=sub2;
    sub2=fliplr(temp);
end
%检验交换后容积约束是否满足
if ~(vIsFeasible(vehicle1,sub1,sub2) && vIsFeasible(vehicle2,sub2,sub1)) 
    flag=0;return
end
%检验交换后时间窗约束是否满足
%if ~(twIsFeasible(vehicle1.client(i1-1),sub2,vehicle1.client(i1+nsub1:end)) && twIsFeasible(vehicle2.client(i2-1),sub1,vehicle2.client(i2+nsub2:end)))
%    flag=0;return
%end
%都满足，交换
vehicle1.client=[vehicle1.client(1:i1-1),sub2,vehicle1.client(i1+nsub1:end)];
vehicle2.client=[vehicle2.client(1:i2-1),sub1,vehicle2.client(i2+nsub2:end)];
vehicle1=calAt(vehicle1);vehicle1=calV(vehicle1,sub1,sub2);
vehicle2=calAt(vehicle2);vehicle2=calV(vehicle2,sub2,sub1); %计算更新后的路径开始时间和容量
end
function vehicle=calV(vehicle,sub1,sub2)%检验交换后容积约束是否满足
for k=1:length(sub1)
    vehicle.v=vehicle.v+sub1(k).d; %加上代表把这个客户移出路线
end
for k=1:length(sub2)
    vehicle.v=vehicle.v-sub2(k).d;
end
end
function flag=vIsFeasible(vehicle,sub1,sub2)%检验交换后容积约束是否满足
flag=1;
for k=1:length(sub1)
    vehicle.v=vehicle.v+sub1(k).d;
end
for k=1:length(sub2)
    vehicle.v=vehicle.v-sub2(k).d;
    if vehicle.v < 0
        flag=0;return
    end
end
end