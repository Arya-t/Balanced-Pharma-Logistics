clear all;close all;clc
data1=importdata('72.txt');
data2=importdata('72depot4.txt');
% data1(:,2)=data1(:,2)-data1(1,2);
% data1(:,3)=data1(:,3)-data1(1,3);
% fprintf('SAVN\n');
% fprintf('T0\titer\tr\tkmax\n');
% fprintf('%d\t%d\t%f\t%d\n',T0,iter,r,kmax);
fprintf('Temperature\tbest solution\tglobal best\tk\ttime\n');
%% 初始化顾客的坐标、时间窗上界、下界、需求量、服务时间
client=struct('num',0,'x',0,'y',0,'d',0,'e',0,'l',0,'s',0,'at',0,'bs',0);
%% 相关参数设定
global vehCapacity MAX 
%vehCapacity=190; %标准多车场数据144
vehCapacity=200; %标准多车场数据72;标准多车场数据48
%vehCapacity=195; %标准多车场数据96
%vehCapacity=80; %真实医院数据
MAX=1000;
%% 初始化车场的坐标、车队数量
depot=struct('num',0,'x',0,'y',0,'ca', 0,'e',0,'l',0,'s',0,'at',0,'bs',0); %每个车场具有车辆数为ca
vehicle=struct('num',0,'v',vehCapacity,'client',client, 'sedepot',depot );
for i=1:length(data1)
    client(i).num=data1(i,1);
    client(i).x=data1(i,2);
    client(i).y=data1(i,3);
    client(i).d=data1(i,4);
    client(i).e=data1(i,5);
    client(i).l=data1(i,6);
    client(i).s=data1(i,7);
end
client(1).at=0;client(1).bs=0; %虚拟车长的服务时间也为0
for i=1:length(data2)
    depot(i).num=data2(i,1);
    depot(i).x=data2(i,2);
    depot(i).y=data2(i,3);
    depot(i).ca=data2(i,4);
    depot(i).e=0;
    depot(i).l=0;
    depot(i).s=0;
    depot(i).bs=0;
end
%% 进行分区   
C1=zeros(length(client)-1,2); 
C2=zeros(length(depot),2);
for i=1:length(client)-1
    C1(i,:)=[client(i+1).x client(i+1).y];
end
for j=1:length(depot)
    C2(j,:)=[depot(j).x depot(j).y];
end
check= 1;
cluster=cluster_fun(C1,C2);
minclient=1;maxclient=100; %每个车场最少&最多服务的客户数量,需人为设定
while check==1
    for i=1:length(depot)
        cluster1=cell2mat(cluster(i));
        if length(cluster1)<minclient||length(cluster1)>=maxclient
            check=0;
        end
    end
    if check==0
        cluster=cluster_fun(C1,C2);
        check=1;
    else
        check=0;
    end
end
%显示初始分布图  
 grid on;%显示表格
 scatter(C1(:,1) ,C1(:,2),'filled'); %filled为实心圆，该函数可以把C1中所有坐标的点都画出来。
 hold on
 sz2=140;
 scatter(C2(:,1),C2(:,2),sz2,'d');
%绘制聚类结果  
for i=1:length(depot)  
    scatter(cluster{i}(:,1),cluster{i}(:,2),'filled');  
    hold on  
    grid on;%显示表格
end 

diary('RE144depot6.txt');
bestob=inf;
for ii=2:5
vehicle_cell={vehicle,vehicle,vehicle,vehicle,vehicle,vehicle};
Vehiclenum=0;
fprintf('【%d】\n',ii);
for c=1:length(depot) %每个车场都解一遍
    %% 初始化每个分区的坐标、时间窗上界、下界、需求量、服务时间
    eachcluster=struct('num',0,'x',0,'y',0,'d',0,'e',0,'l',0,'s',0,'at',0,'bs',0);
%% 初始化sa参数
    T0 = 5000;                %初始温度
    iter = 200;  %内部蒙特卡洛循环迭代次数
    r = 0.98;                 %降温系数
    kmax=8;
    Ccluster=cell2mat(cluster(c));
    locate1 = ismember(Ccluster,C2,'rows');
    locate2 = ~ismember(Ccluster,C2,'rows');
    finddepot = Ccluster(locate1,:); %找到该cluster出发返回的车场坐标
    findclient = Ccluster(locate2,:); %找到该cluster包含的客户坐标
    for k=1:length(depot)
        if finddepot(1,1)==depot(k).x&&finddepot(1,2)==depot(k).y
            eachcluster(1).num=depot(k).num;%定义车场的信息
            eachcluster(1).x=finddepot(1,1);
            eachcluster(1).y=finddepot(1,2);
            eachcluster(1).d=0;
            eachcluster(1).e=0;
            eachcluster(1).l=700;
            eachcluster(1).s=0;
        end
    end
    for t=1:length(findclient)
       eachcluster(t+1).x=findclient(t,1);
       eachcluster(t+1).y=findclient(t,2);%定义客户的坐标
        for j=1:length(data1)
            if eachcluster(t+1).x==data1(j,2)&&eachcluster(t+1).y==data1(j,3)
                eachcluster(t+1).num=data1(j,1);
                eachcluster(t+1).d=data1(j,4);
                eachcluster(t+1).e=data1(j,5);
                eachcluster(t+1).l=data1(j,6);
                eachcluster(t+1).s=data1(j,7);
            end
        end
    end
    %% 产生初始解
    vehicle=[];
    vehicle1=[];
    vehicle2=[];
    vehicle = GenerateInitialSolutionPFIH(eachcluster,vehicle);
    ob=cal_ob(vehicle);

    history = ob;
    solrecord = [];
    solrecord = [solrecord history];
    record=[];
    k=1;
    count=0;
    tic;
    %% 外循环
    while 1               %多次迭代扰动，一种蒙特卡洛方法，温度降低之前多次实验
        current_best = inf;         %记录当前内循环最优目标函数值
        %内循环
        for i = 1:iter     %多次迭代扰动，一种蒙特卡洛方法，温度降低之前多次实验
            tmp_vehicle=GenerteNewSolution(vehicle,k); %这里体现了变邻域（改变子路径的长度范围）
            %printvehicle(tmp_vehicle);
            tmp_ob = cal_ob(tmp_vehicle);%计算新状态目标函数值
            delta_e = tmp_ob-ob;     %新老状态目标函数值的差值，相当于能量

            if delta_e < 0                     %新路线好于旧路线，用新路线代替旧路线
                vehicle = tmp_vehicle;
                ob = tmp_ob;
            elseif exp(-delta_e/T0) > rand(1)  %以概率选择是否接受新解
                vehicle = tmp_vehicle;         %可能得到较差的解
                ob = tmp_ob;
            end

            if ob < current_best  %记录当前内循环最优目标函数值
                current_best = ob;
                vehicle1=vehicle;
            end
        end
        if current_best < history     %记录外循环最优目标函数值
            history = current_best;
            vehicle2 = vehicle1;
            solrecord = [solrecord history];
            count=0;
            %k=1;
        else%if k~=kmax
            k=mod(k,kmax)+1; %b = mod(a,m) 返回用 m 除以 a 后的余数，其中 a 是被除数，m 是除数
            count=count+1;
        end
        if T0<1 && count>100
            break;
        end
        time = toc;
        %record the best solution associate with each level of temperature
        fprintf('%f\t%f\t%f\t%d\t%f\n',T0,current_best,history,k,time);
        record=[record;T0,current_best,history,k,time];
        %update temperature
        T0 = T0*r;
        MAX=MAX*3;
        if length(vehicle)==1
            vehicle2=vehicle;
        end
    end
    %% 输出
    [minhis,J]=min(record(:,3));
    fprintf('best\t%f\ntime\t%f\n',record(J,3),record(J,end));

    totaldis=0;
    for i=1:length(vehicle2)
        for j=1:length(vehicle2(i).client)-1
            totaldis=totaldis+dist(vehicle2(i).client(j),vehicle2(i).client(j+1));
        end
    end
    fprintf('总路程\t%f\n',totaldis);

    fprintf('车辆数\t%d\n',length(vehicle2));
    fprintf('出发车场\t%d',vehicle2(1).client(1).num);
    %fprintf('返回车场\t%d',vehicle2(r).sedepot(2).num);
    fprintf('\n');

    for q=1:length(vehicle2)
        for j=1:length(vehicle2(q).client)
        fprintf('%d-->',vehicle2(q).client(j).num);
        end
        fprintf('\n');
    end
    fprintf('\n');
    vehicle_cell{c}=vehicle2;
    fprintf('\n\n\n'); 
Vehiclenum=Vehiclenum + length(vehicle2);
end
 fprintf('\n');
 fixcost=0;ob=0;alltranscost=0;allpunish=0;allgoodloss=0;totalco2cost=0;allcoldcost=0;alltotaldis=0;
for i=1:length(depot) 
   [alltotaldis1,ob1,fixcost1,alltranscost1,allpunish1,allgoodloss1,totalco2cost1,allcoldcost1]=allcal_ob(vehicle_cell{i});
    vehicletemp=vehicle_cell{i};
    for m=1:length(vehicletemp)
        fprintf('\n');
        for j=1:length(vehicletemp(m).client)
            fprintf('%d-->',vehicletemp(m).client(j).num);
        end
        fprintf('\n');
    end
    fixcost=fixcost + fixcost1;
    ob=ob + ob1;
    alltranscost = alltranscost + alltranscost1;
    allpunish=allpunish + allpunish1;
    allgoodloss=allgoodloss + allgoodloss1;
    totalco2cost=totalco2cost + totalco2cost1;
    allcoldcost=allcoldcost + allcoldcost1;
    alltotaldis=alltotaldis + alltotaldis1;
end
fprintf('\n');
fprintf('\n');
fprintf('固定成本\t%f\n',fixcost);
fprintf('总配送成本\t%f\n',ob);
fprintf('总运输成本\t%f\n',alltranscost);
fprintf('总惩罚成本\t%f\n',allpunish);
fprintf('总货损成本\t%f\n',allgoodloss);
fprintf('总碳排放成本\t%f\n',totalco2cost);
fprintf('总制冷成本\t%f\n',allcoldcost);
fprintf('总配送路程\t%f\n',alltotaldis);
fprintf('总车辆数\t%d\n',Vehiclenum);
if ob<bestob
    bestob=ob;
    bestvehicle_cell=vehicle_cell;
    bestVehiclenum=Vehiclenum;
end
end
 fprintf('\n');
 bfixcost=0;bob=0;balltranscost=0;ballpunish=0;ballgoodloss=0;btotalco2cost=0;ballcoldcost=0;balltotaldis=0;
for i=1:length(depot) 
   [balltotaldis1,bob1,bfixcost1,balltranscost1,ballpunish1,ballgoodloss1,btotalco2cost1,ballcoldcost1]=allcal_ob(bestvehicle_cell{i});
    bvehicletemp=bestvehicle_cell{i};
    for m=1:length(bvehicletemp)
        fprintf('\n');
        for j=1:length(bvehicletemp(m).client)
            fprintf('%d-->',bvehicletemp(m).client(j).num);
        end
        fprintf('\n');
    end
    bfixcost=bfixcost + bfixcost1;
    bob=bob + bob1;
    balltranscost = balltranscost + balltranscost1;
    ballpunish=ballpunish + ballpunish1;
    ballgoodloss=ballgoodloss + ballgoodloss1;
    btotalco2cost=btotalco2cost + btotalco2cost1;
    ballcoldcost=ballcoldcost + ballcoldcost1;
    balltotaldis=balltotaldis + balltotaldis1;
end
fprintf('\n');
fprintf('\n');
fprintf('最优方案各项成本如下：\n');
fprintf('固定成本\t%f\n',bfixcost);
fprintf('总配送成本\t%f\n',bob);
fprintf('总运输成本\t%f\n',balltranscost);
fprintf('总惩罚成本\t%f\n',ballpunish);
fprintf('总货损成本\t%f\n',ballgoodloss);
fprintf('总碳排放成本\t%f\n',btotalco2cost);
fprintf('总制冷成本\t%f\n',ballcoldcost);
fprintf('总配送路程\t%f\n',balltotaldis);
fprintf('总车辆数\t%d\n',bestVehiclenum);
diary off

%卡在通过循环把所有图结果显示出来 
figure(1)%作最短路径图
%描点
for i=2:length(client)
    plot(client(i).x,client(i).y,'o','markerface','g','markersize',6);
    hold on
end
hold on
for j=1:length(depot)
    plot(depot(j).x,depot(j).y,'s','markerface','r','markersize',8);
    hold on
end
hold on 
for fi=1:length(vehicle_cell)
    vehicle2=vehicle_cell{fi};
    [m,n]=size(vehicle2); %有n条线路  
    for i=1:n
        for j=2:length(vehicle2(i).client)-1
            dotx=[vehicle2(i).client(j-1).x, vehicle2(i).client(j).x];
            doty=[vehicle2(i).client(j-1).y, vehicle2(i).client(j).y];
            plot(dotx,doty,'-c','Linewidth',1);
            hold on
        end
    end
end
grid on
title('单一车场返回','Fontsize',14)
figure(2) %作收敛趋势图
plot(solrecord);    %画出收敛曲线
title('SAVN搜索过程');
text(90,800,strcat('最终搜索结果：' ,num2str(history)));





