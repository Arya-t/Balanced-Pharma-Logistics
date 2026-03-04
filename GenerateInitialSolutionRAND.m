function vehicle = GenerateInitialSolutionRAND(client,vehicle)
global vehCapacity
if ~IsSolution(client)
    fprintf('No Solution!\n');
    return
end
r=0;
while length(client)~=1 
%=========如果还有未分配车辆路径的客户,生成一条新的空路径====================
    r=r+1;  
    vehicle(r).num=r;
    vehicle(r).v=vehCapacity;
    vehicle(r).client=[client(1) client(1)];
    while length(client)~=1
        ck=2+floor( ( length(client)  -2 +0.99999)*rand); %随机选择被插入客户
        if client(ck).d > vehicle(r).v %载重约束
            break
        end
        if ~twIsFeasible(vehicle(r).client(end-1),client(ck),vehicle(r).client(end)) %时间窗约束
            break
        end
        vehicle(r)=InsertClient(vehicle(r),client(ck),length(vehicle(r).client)-1);
        client=[client(1:ck-1) client(ck+1:end)];%更新ck的插入标志        
    end  
end
end