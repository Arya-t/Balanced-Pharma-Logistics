clear all;close all;clc
diary('RE144depot4.txt');
bestob=inf;
for ii=2:5
    fprintf('【%d】\n',ii);
    clearvars -except data ii bestob bestzresult bestxresult bestvehicle
    
global vehCapacity MAX  
%% 相关参数设定
vehCapacity=190; %标准多车场数据144
%vehCapacity=200; %标准多车场数据72;标准多车场数据48
%vehCapacity=195; %标准多车场数据96
%vehCapacity=80; %真实医院数据
MAX=1000;
%% 初始化sa参数
T0 = 5000;                %初始温度
iter = 200;  %内部蒙特卡洛循环迭代次数
r0 = 0.98;                 %降温系数
kmax=8;
data1=importdata('144.txt');
data2=importdata('144depot4.txt');
%data1(:,2)=data1(:,2)+data1(1,2);
%data1(:,3)=data1(:,3)+data1(1,3); %所有客户相对于虚拟车场的地理位置
% fprintf('SAVN\n');
% fprintf('T0\titer\tr\tkmax\n');
% fprintf('%d\t%d\t%f\t%d\n',T0,iter,r,kmax);
fprintf('Temperature\tbest solution\tglobal best\tk\ttime\n');
%% 初始化顾客的坐标、时间窗上界、下界、需求量、服务时间
client=struct('num',0,'x',0,'y',0,'d',0,'e',0,'l',0,'s',0,'at',0,'bs',0);
%% 初始化车场的坐标、车队数量
depot=struct('num',0,'x',0,'y',0,'ca', 0,'e',0,'l',0,'s',0,'at',0,'bs',0); %每个车场具有车辆数为ca，从该车场出发的车辆数为from，返回至该车场的车辆数为to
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
depot_info=zeros(length(depot),3); %构造数组存放从某一车场出发和返回的车辆数
for i=1:length(depot_info)
    depot_info(i,1)=[depot(i).num];
end
%% floyd算法算出车场之间最短路矩阵
W = ones(length(depot)) * inf; %权矩阵初始化
for i = 1:(length(depot))
    W(i,i) = 0;
end
%计算车场之间的直接距离
for i=1:length(depot)
    for j=i+1:length(depot)
        %if dist(depot(i),depot(j))<45
        if dist(depot(i),depot(j))<60
            W(i,j)=dist(depot(i),depot(j));
            W(j,i)=W(i,j);
        end
    end
end  
[d,r]=floyd(W);


disp('--------------------------')

for i = 1 : length(depot)
  for j = 1 : length(depot)
   DisplayPath(r, i, j);
  end
end

%% 产生初始解
[vehicle,depot_info] = GenerateInitialSolutionPFIH(client,depot,vehicle,depot_info);
%[vehicle,imbalance_depot,depot_info]=ImbalanceElimination(vehicle,depot,depot_info);
[vehicle,xresult,zresult] = Postbalance(d,vehicle,depot,depot_info);
ob=cal_ob(vehicle)+zresult;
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
        [tmp_vehicle,tmp_depot_info,change]=GenerteNewSolution(vehicle,depot,k); %这里体现了变邻域（改变子路径的长度范围）
        %[tmp_vehicle,imbalance_depot,depot_info]=ImbalanceElimination(tmp_vehicle,depot,depot_info);
        if change==1
            [tmp_vehicle,tmp_xresult,tmp_zresult] = Postbalance(d,tmp_vehicle,depot,tmp_depot_info);
        else
            tmp_zresult=zresult;
            tmp_xresult=xresult;
        end
        tmp_ob = cal_ob(tmp_vehicle)+tmp_zresult;%计算新状态目标函数值
        delta_e = tmp_ob-ob;     %新老状态目标函数值的差值，相当于能量
        
        if delta_e < 0                     %新路线好于旧路线，用新路线代替旧路线
            vehicle = tmp_vehicle;
            depot_info=tmp_depot_info;
            ob = tmp_ob;
            xresult=tmp_xresult;
            zresult=tmp_zresult;
        elseif exp(-delta_e/T0) > rand(1)  %以概率选择是否接受新解
            vehicle = tmp_vehicle;         %可能得到较差的解
            ob = tmp_ob;
            depot_info=tmp_depot_info;
            xresult=tmp_xresult;
            zresult=tmp_zresult;
        end
        
        if ob < current_best  %记录当前内循环最优目标函数值
            current_best = ob;
            vehicle1=vehicle;
            depot_info1=depot_info;
            xresult1=xresult;
            zresult1=zresult;
        end
    end
    if current_best < history     %记录外循环最优目标函数值
        history = current_best;
        vehicle2 = vehicle1;
        depot_info2=depot_info1;
        xresult2=xresult1;
        zresult2=zresult1;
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
    T0 = T0*r0;
    MAX=MAX*3;
end

%% 输出
[minhis,J]=min(record(:,3));
fprintf('best\t%f\ntime\t%f\n',record(J,3),record(J,end));
[alltotaldis,ob,fixcost,alltranscost,allpunish,allgoodloss,totalco2cost,allcoldcost]=allcal_ob(vehicle2);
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

fprintf('车辆数\t%d\n',length(vehicle2));
for r=1:length(vehicle2)
    fprintf('出发车场\t%d\t',vehicle2(r).sedepot(1).num);
    fprintf('返回车场\t%d',vehicle2(r).sedepot(2).num);
    fprintf('\n');
    for j=1:length(vehicle2(r).client)
        fprintf('-%d-',vehicle2(r).client(j).num);
    end
    fprintf('\n');
end
fprintf('事后车场调配情况\t\n\n');
for i=1:length(xresult2)
    for j=1:length(xresult2)
        if xresult2(i,j)~=0
            fprintf('从车场%d派出%d辆车到车场%d\n\n',i,xresult2(i,j),j);
        end
    end
end
fprintf('调配所用成本\t%f',zresult2); 
fprintf('\n');
fprintf('总成本\t%f',ob+zresult2);
fprintf('\n\n\n'); 
if ob+zresult2<bestob
    bestob=ob + zresult2;
    bestvehicle=vehicle2;
    bestzresult=zresult2;
    bestxresult=xresult2;
end
end
fprintf('\n');
[balltotaldis,bob,bfixcost,balltranscost,ballpunish,ballgoodloss,btotalco2cost,ballcoldcost]=allcal_ob(bestvehicle);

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
fprintf('总车辆数\t%d\n',length(bestvehicle));
for r=1:length(bestvehicle)
    fprintf('出发车场\t%d\t',bestvehicle(r).sedepot(1).num);
    fprintf('返回车场\t%d',bestvehicle(r).sedepot(2).num);
    fprintf('\n');
    for j=1:length(bestvehicle(r).client)
        fprintf('-%d-',bestvehicle(r).client(j).num);
    end
    fprintf('\n');
end
fprintf('事后车场调配情况\t\n\n');
for i=1:length(bestxresult)
    for j=1:length(bestxresult)
        if bestxresult(i,j)~=0
            fprintf('从车场%d派出%d辆车到车场%d\n\n',i,bestxresult(i,j),j);
        end
    end
end
fprintf('调配所用成本\t%f',bestzresult); 
fprintf('\n');
fprintf('总成本\t%f',bob+bestzresult);
diary off
% for r=1:length(vehicle2
%     weight=0;
%     for i=2:length(vehicle2(r).client)
%         weight=weight+vehicle2(r).client(i).d;
%         if vehicle2(r).client(i).at > vehicle2(r).client(i).l+8
%             frpintf('vehicle(%d) client(%d) tw error!\n',r,i);
%         end
%     end
%     if weight>vehCapacity
%         frpintf('vehicle(%d) v error!\n',i);
%     end
% end
grid on
title('开放式车场返回','Fontsize',14)
figure(2) %作收敛趋势图
plot(solrecord);    %画出收敛曲线
title('SAVN搜索过程');
text(90,800,strcat('最终搜索结果：' ,num2str(history)));


figure(1)%作最短路径图
[m,n]=size(vehicle2); %有n条线路
%描点
for i=2:length(client)
    plot(client(i).x,client(i).y,'o','markerface','g','markersize',10);
    hold on
end
hold on
for j=1:length(depot)
    plot(depot(j).x,depot(j).y,'s','markerface','r','markersize',10);
    hold on
end
hold on   
for i=1:n
    for j=2:length(vehicle2(i).client)-1
        if j==2
            dotx=[vehicle2(i).sedepot(1).x, vehicle2(i).client(j).x];
            doty=[vehicle2(i).sedepot(1).y, vehicle2(i).client(j).y];
            plot(dotx,doty,'-*c','Linewidth',1.5);
            hold on
        else
            dotx=[vehicle2(i).client(j-1).x, vehicle2(i).client(j).x];
            doty=[vehicle2(i).client(j-1).y, vehicle2(i).client(j).y];
            plot(dotx,doty,'-c','Linewidth',0.5);
            hold on
        end
    end
    dotx=[vehicle2(i).client(j).x, vehicle2(i).sedepot(2).x ];
    doty=[vehicle2(i).client(j).y, vehicle2(i).sedepot(2).y];
    plot(dotx,doty,'-*c','Linewidth',0.5);
    hold on
end



