data=xlsread('a.xlsx','Sheet3');

data1=data(1:4:end,1);
plot(data1,'k');
hold on;

data2=data(1:5:end,2);
plot(data2,':k');
hold on;

plot(data(:,3),':k');
hold on;

data4=data(1:4:end,4);
plot(data4,'-.k');
hold on;

axis([0 length(data4) 95000 140000]);

set(gcf,'unit','centimeters','position',[10 5 14 8]);

xlabel('迭代次数');
ylabel('总配送成本');
legend('SAVN','SA','VNS','SAVN-rand');
hold off;