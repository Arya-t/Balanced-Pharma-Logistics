function vehicle = InsertClient(vehicle,client,I)%将客户插入路径，调用了calAt
vehicle.v=vehicle.v-client.d; %计算剩余装载量
vehicle.client=[vehicle.client(1:I) client vehicle.client(I+1:end)]; %1是指的出发中心
vehicle=calAt(vehicle);
end