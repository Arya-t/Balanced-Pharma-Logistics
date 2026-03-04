function vehicle = calAt(vehicle) %计算一条路线中每个客户的开始服务时间
%已知vehicle.client(1).at=vehicle.client(1).bs=0;
for i=2:length(vehicle.client)
    vehicle.client(i).at=vehicle.client(i-1).bs+vehicle.client(i-1).s+wastetime(vehicle.client(i-1),vehicle.client(i));
    vehicle.client(i).bs = max(vehicle.client(i).e,vehicle.client(i).at); %计算开始时间
end
end
