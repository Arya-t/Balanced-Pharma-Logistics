function [vehicle,xresult,zresult] = Postbalance(d,vehicle,depot,depot_info)
%% 进行事后调配,消灭缺车的车场
wr=zeros(length(depot),1);
for i=1:length(depot_info)
    wr(i)=depot_info(i,3)-depot_info(i,2);
end

%% 调用cplex求解算例
% 数据
 n = size(d,1);
 x = intvar(n,n,'full');   % x代表从车场i调配至车场j的车辆数
 qa = zeros(1,n); %存放配送完成后每个车场具有的车辆数量
 u=10;%均衡状态下每个车场应达到的车辆数
 %配送完成后各车场现有车辆数
 for i=1:length(wr)
     qa(i)=wr(i)+depot(i).ca;
 end
 % 逐一添加约束
 C = [];
 for i = 1:n
     for j = 1:n
         C = [C;x(i,j)>=0];
     end
     s1 = sum(x(i,:));
     C =[C; s1<=qa(i)];
 end
 for i = 1:n %针对所有车场
    s = (sum(x(:,i))-sum(x(i,:)));
    C = [C;(s +  qa(i))>= u];
 end
 ops = sdpsettings('verbose',0,'solver','cplex','cachesolvers',1);
 % 目标函数计算：最小化成本之和（固定成本+运输成本+碳排放成本）
 global vehcost1 %车的固定成本
vehcost1=250; %标准多车场数据
%vehcost1=100; %真实医院数据
Cltrans=10; beta=0.2; %运输成本系数
%Cemis=0.1; eo=2.61; Por=0.2; %真实医院数据碳排放成本系数，碳排放系数，空车时单位距离燃料消耗
Cemis=0.1; eo=2.61; Por=0.1; %标准多车场数据碳排放成本系数，碳排放系数，空车时单位距离燃料消耗
 z = sum(vehcost1*sum(x)+ sum(d.*x)*Cltrans*beta + Por*eo*Cemis*sum(d.*x )); %+ d.*r*Cltrans*beta + Por*eo*Cemis*d.*r 
 result = optimize(C,z);
 if result.problem == 0
     xresult = value(x);
     zresult = value(z);
 else
     disp("求解出错")
 end
 yalmip('clear')
end