function vehicle = GenerateInitialSolutionPFIH(client,vehicle)
global vehCapacity
if ~IsSolution(client)
    fprintf('No Solution!\n');
    return
end
alpha=0.7;beta=0.2;gamma=0.1;

r=0;
while length(client)~=1 
%=========如果还有未分配车辆路径的客户,生成一条新的空路径====================
r=r+1;  
vehicle(r).num=r; %车的编号
vehicle(r).v=vehCapacity;
vehicle(r).client=[client(1) client(1)]; %出发点和返回点都是车场
    
    %==========================选择种子客户=====================================
    if r==1 %第一辆车，即第一条路径
        %随机生成并不存在的上一条车辆路径最后一个被访问客户
        j=round(1+(length(client)-1)*rand);  %从未被分配的客户中随机选取一位
        [th1,tmp]=cart2pol(client(j).x,client(j).y); %得到j的极角th1
    else
        [th1,tmp]=cart2pol(vehicle(r-1).client(end-1).x,vehicle(r-1).client(end-1).y); %得到上一条路径最后一个被服务客户的极角th1
    end
    cmin=100000;
    for i=2:length(client) %找到费用最小客户的位置ck，为种子客户
        [th2,tmp]=cart2pol(client(i).x,client(i).y); %得到i的极角th1
        d=dist(client(1),client(i)); %用户距离配送中心的距离
        if (-alpha*d+beta*client(i).l+gamma*(abs(th1-th2)/(2*pi)*d)) < cmin
            cmin=-alpha*d+beta*client(i).l+gamma*(abs(th1-th2)/(2*pi)*d);%cost1的计算公式（）对于插入空路径的客户i，其种子客户费用计算
            ck=i;%该客户所处的位置
        end
    end
    %======================插入种子客户在第一条弧上===========================
    vehicle(r)=InsertClient(vehicle(r),client(ck),1); %将该客户作为路线的第一个访问点
    client=[client(1:ck-1) client(ck+1:end)];%更新ck的插入标志，把第ck个客户移除

    %======如果还有未分配车辆路径的客户,往路径中添加，直到把这条路径插满==============
    IsContinue=1;
    while length(client)~=1 && IsContinue
        %计算每个未分配顾客点的插入费用C(i)，和插入第几条弧I(i)，不能插入时费用为inf
        C2=zeros(length(client)-1,1)+inf; %生成length（client）-1 * 1的inf矩阵
        I=zeros(length(client)-1,1); %一个0矩阵
        for i=2:length(client) %遍历目前还未分配的客户
            [C2(i),I(i)]=calc2(client(i),vehicle(r));
        end
        [tmp,J]=min(C2); %双循环
        %选择插入费用最小的插入，并在未分配列表中删除；如果没有可以插入的，建立一条新的路径
        if tmp~=inf 
            vehicle(r)=InsertClient(vehicle(r),client(J),I(J));
            client=[client(1:J-1) client(J+1:end)];
        else
            IsContinue=0;
        end
    end
end
end

function [c2,I] = calc2(client,vehicle) %计算非种子用户的插入费用，来判断其插入的位置
%输入被插入客户client(i)，vehicle(r)
%先判断是否超重
%再遍历每个可插入位置,确定是否可插入
%如果可插入，各可插入位置的费用，
%返回最小费用c2，及对应插入位置I

%如果不满足容积约束
if client.d > vehicle.v
    c2=inf;I=0;
    return;
end
 %如果不满足时间窗约束
 C2=zeros(length(vehicle.client)-1,1)+inf;
 I=zeros(length(vehicle.client)-1,1);
for i=1:length(vehicle.client)-1 %0-1-2-3-0, 插入第i条弧=插在第i个节点后面
    %判断插入客户是否满足时间窗约束
    if twIsFeasible(vehicle.client(i),client,vehicle.client(i+1:end)) %尝试这条路线的每个可插位置
        C2(i)=subcalc2(vehicle,client,i);%计算c2，i为插入的位置（插到第i个客户后面）
        I(i)=i;
    else
        C2(i)=inf;I(i)=0;
    end    
end
%client插入第i条弧，因为c2最小
[c2,J]=min(C2); %[M,I] = min( ___ )找到A的最小值的索引，并使用前面语法中的任何输入参数在输出向量I中返回它们。该代码会是c2为最小的成本值，J为应插入的位置
I=I(J);
end

function C2 = subcalc2(vehicle,client,i)
newvehicle = InsertClient(vehicle,client,i);
C2=0;
C1trans=40;C1wait=5;C1serve=10; %附加成本的系数
Ctrans=C1trans*(dist(newvehicle.client(i),newvehicle.client(i+1))+dist(newvehicle.client(i+1),newvehicle.client(i+2))-dist(vehicle.client(i),vehicle.client(i+1)));
Cserve=C1serve*newvehicle.client(i+1).s;
Cwait=C1wait*(newvehicle.client(i+1).bs-newvehicle.client(i+1).at);
Ccur=Ctrans+Cwait+Cserve;
Csucc=0;
for j=i+1:length(vehicle.client)-1
	Csucc=Csucc+(newvehicle.client(j+1).bs-newvehicle.client(j+1).at)-(vehicle.client(j).bs-vehicle.client(j).at); %插入新客户后后续客户节点的等待时间之差
end
Csucc=Csucc*C1wait;
C2=Ccur+Csucc;
end
