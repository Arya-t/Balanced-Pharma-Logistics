function vehicle = LocalResearch(vehicle,r)
%IsDelete1=0;IsDelete2=0;
%随机选择2-opt、or-opt,概率1.5
for i=1:length(r) %r为两条进行了扰动的路径
    if length(vehicle(r(i)).client) >=6
        if rand<=0.5
            vehicle(r(i))=twoOpt(vehicle(r(i)));
        else
            vehicle(r(i))=orOpt(vehicle(r(i)));
        end
    elseif length(vehicle(r(i)).client) >=4
        vehicle(r(i))=twoOpt(vehicle(r(i)));
    end
end
end

function vehicle = twoOpt(vehicle)
%i属于1到length-3
%j属于i+2到end-1 0到length-1-i-2=length-i-3
best=vehicle;
bestob=cal_ob(vehicle);
tmp_vehicle=vehicle;
for i=1:length(vehicle.client)-3
    for j=i+2:length(vehicle.client)-1
        tmp_vehicle.client=[vehicle.client(1:i),fliplr(vehicle.client(i+1:j)),vehicle.client(j+1:end)];
        tmp_vehicle=calAt(tmp_vehicle);
        tmp_ob = cal_ob(tmp_vehicle);
        if tmp_ob < bestob
            best=tmp_vehicle;
            bestob=tmp_ob;
        end
    end
end
vehicle=best;
end

function vehicle = orOpt(vehicle) %四个点，分成两队，交换顺序
%i属于2到length-4 0到length-6
%j属于i+3到length-1 0到length-1-i-3=length-i-4
best=vehicle;
bestob=cal_ob(vehicle);
tmp_vehicle=vehicle;
for i=2:length(vehicle.client)-4
    for j=i+3:length(vehicle.client)-1
        tmp_vehicle.client=[vehicle.client(1:i-1),vehicle.client(i+2:j),vehicle.client(i:i+1),vehicle.client(j+1:end)];
        tmp_vehicle=calAt(tmp_vehicle);
        tmp_ob = cal_ob(tmp_vehicle);
        if tmp_ob < bestob
            best=tmp_vehicle;
            bestob=tmp_ob;
        end
    end
end
vehicle=best;
end