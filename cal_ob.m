function ob = cal_ob(vehicle)%总成本，调用了transcost,pugoose
% 固定成本：length(vehicle)*vehcost1
% 运输成本：行驶时间（与路程、速度有关）  ctt：实际上只考虑跟行驶距离相关
% 惩罚成本：与到达时间有关
% 运输过程中的货损成本：
% 装卸过程中的货损成本：
%碳排放成本：与行驶距离，装载量相关
%制冷成本：与行驶时间，服务时间相关
global vehcost1 %车的固定成本
vehcost1=500; %标准多车场数据
%vehcost1=200; %真实医院数据，之后也设置的500
fixcost=length(vehicle)*vehcost1;
ob=fixcost;
for r=1:length(vehicle)
    [punish,goodloss,coldcost]=pugoose(vehicle(r).client); %计算时间窗惩罚成本，货损成本，制冷成本
    co2cost0=co2cost(vehicle(r).client);
    transcost0=transcost(vehicle(r).client);
    ob=ob+transcost0+co2cost0+punish+goodloss+coldcost;
end
end
function totaltanscost= transcost(client)% 运输成本,调用了transcost1
totaldis=0;C1trans=10; %Cltrans指的是配送过程中路径成本系数
    for i=1:length(client)-1
        totaldis=totaldis+dist(client(i),client(i+1));
    end
totaltanscost=C1trans*totaldis;
end
function totalco2cost = co2cost(client)%碳排放成本
uptodis=0; Cemis=0.1; carboncost=0;
eo=2.61; Por=0.1; Pmax=0.2; %碳排放设定：碳排放系数e0，空车时单位距离燃料消耗，满载时单位距离燃料消耗；标准多车场数据
%eo=2.61; Por=0.2; Pmax=0.4; %真实医院数据
    for i=2:length(client)-1 %双重循环
        for j=1:i-1
            uptodis=uptodis+dist(client(j),client(i));
        end
        carboncost = carboncost + (Por + client(i).d*(Pmax-Por))*eo*Cemis*uptodis;
    end
totalco2cost=carboncost + Por*eo*Cemis*dist(client(end-1),client(1));
end
function [punish,goodloss,coldcost] = pugoose(client)%计算时间窗惩罚和正常货损+搬运货损+制冷成本
global MAX
hardtw=8;C1wait=5; Cdelay=10; Ccold=4.5;
beta=0.005;rho=1; mu=0.01; %计算货损及搬运损失的系数
punish=0;goodloss=0;coldcost=0;
for i=2:length(client)-1
   punish = punish+C1wait*(client(i).bs-client(i).at)/6; %对客户开始服务的时间一定大于等于到达客户的时间
   if client(i).at > client(i).l && client(i).at <= client(i).l+hardtw
       punish = punish+(client(i).at-client(i).l)*Cdelay/6;
   elseif client(i).at > client(i).l+hardtw
       punish = punish+hardtw^2*Cdelay/6+MAX*(client(i).at-client(i).l-hardtw)^3;
   end
   goodloss = goodloss+(1-exp(-beta*(client(i).bs-client(1).bs)))*client(i).d*rho+mu*client(i).d; %货损及搬运损失
   coldcost = coldcost +(client(i).bs-client(1).bs+client(i).s)*Ccold/60; %制冷成本
end
end
