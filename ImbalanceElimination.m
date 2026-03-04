function [vehicle,imbalance_depot,depot_info] = ImbalanceElimination(vehicle,depot,depot_info)
global vehCapacity
%% 初始化存放不均衡车场及其路线信息
flag=0;
imbalance_depot=cell(4,3); %存放车场信息，与该车场相关的路线信息，不均衡情况
%% 检验生成的方案各车场是否均衡
for i=1:length(depot_info)
    wr=depot_info(i,3)-depot_info(i,2);
    imbalance_depot{i,1}=depot(i);
    imbalance_depot{i,3}=wr;
    vehicle_temp=struct('num',0,'v',vehCapacity,'client',[], 'sedepot',[] );
    vehicle_change0=struct('num',0,'v',vehCapacity,'client',[], 'sedepot',[] );
    m=0;
    if wr>0 %如果第i个车场进的车多于派出去的车
        flag=1;
        for r=1:length(vehicle) %将所有返回车场为i的路线放在一个数组里
           if vehicle(r).sedepot(2).num==i
                m=m+1;
                vehicle_temp(m).num=vehicle(r).num;
                vehicle_temp(m).v=vehicle(r).v;
                vehicle_temp(m).client=vehicle(r).client;
                vehicle_temp(m).sedepot=vehicle(r).sedepot;
            end
        end
    end
imbalance_depot{i,2}=vehicle_temp;   
end     
%进行协调，imblance存放了不均衡的车场信息，需要参与调配的路线信息，以及不均衡程度，不同车场的路线信息可能会重复
if flag==1
    vehicle_add=struct('num',0,'v',vehCapacity,'client',[], 'sedepot',[] );
    vehicle_change=struct('num',0,'v',vehCapacity,'client',[], 'sedepot',[] );
    ra=0;
    for i=1:length(imbalance_depot)
        if imbalance_depot{i,3}>0 %只对进的车多于派出去的车的车场进行操作
            vehicle_change=imbalance_depot{i,2};
            s=randperm(length(vehicle_change));%p = randperm(n) 返回行向量，其中包含从 1 到 n 没有重复元素的整数随机排列。
            r=s(1:imbalance_depot{i,3}); %选了excess条路径,r里存放这excess条路径编号
            mm=setdiff(s,r);%取s和r的差集
            for t=1:length(mm)
                vehicle_change0(t)=vehicle_change(mm(t)); %不用参与调配的路线集合
            end
            for k=1:length(r)
                cg_dis=10000000000;
                for j=1:length(imbalance_depot)
                    if imbalance_depot{j,3}<0 %找到派出去的车多于进的车的车场
                        d0=dist(vehicle_change(r(k)).client(end-1),imbalance_depot{j,1});
                        if d0<cg_dis && j~=i
                            cg_ed=j;%找到距离最近的车场编号作为该路线的最终返回车场
                        end
                    end
                end
                vehicle_change(r(k)).sedepot(2)=depot(cg_ed); %更新返回车场编号
                imbalance_depot{cg_ed,3}=imbalance_depot{cg_ed,3}+1; %对新车场的均衡状态进行更新
            end
            imbalance_depot{i,2}=vehicle_change0; %更新该车场包含路线信息   
            imbalance_depot{i,3}=0;
        end
        for r=1:length(vehicle_change)
            vehicle_add(ra+1)=vehicle_change(r);%存放修改了返回车场的路线
            ra=ra+1;
        end 
    end
    for i=1:length(vehicle_change)
        for j=1:length(vehicle)
            if vehicle_change(i).num==vehicle(j).num
                vehicle(j)=vehicle_change(i);
            end
        end
    end
end
depot_info=zeros(length(depot),3); %构造数组存放从某一车场出发和返回的车辆数
for i=1:length(depot_info)
    depot_info(i,1)=depot(i).num; 
end
for j=1:length(vehicle) 
    for i=1:length(depot)
        if vehicle(j).sedepot(1).num==depot(i).num
            depot_info(i,2)=depot_info(i,2)+1;
        end
        if vehicle(j).sedepot(2).num==depot(i).num
            depot_info(i,3)=depot_info(i,3)+1;
        end
    end          
end
end

