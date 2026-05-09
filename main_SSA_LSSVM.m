clc;clear;close all;format compact
addpath(genpath('LSSVMlabv1_8'));
%%
% data=xlsread('data.xlsx','B2:E193');%%多位预测，默认最后一列为输出，前面列为输入
data=xlsread('data3.xlsx','Sheet3','F2:F1439');%%单维预测，只有一列数据，每列数据独立

[x,y]=data_process(data,12);%前12个时刻 预测下一个时刻
%归一化
[xs,mappingx]=mapminmax(x',0,1);x=xs';
[ys,mappingy]=mapminmax(y',0,1);y=ys';
%划分数据
n=size(x,1);
m=round(n*0.9);%前90%训练，对最后10%进行预测
train_x=x(1:m,:);
test_x=x(m+1:end,:);
train_y=y(1:m,:);
test_y=y(m+1:end,:);
%% ssa优化lssvm 参数
typeID='function estimation';
kernelnamescell='RBF_kernel';
[x,trace]=ssa_lssvm(typeID,kernelnamescell,train_x,train_y,test_x,test_y);
figure;plot(trace,'linewidth',1.2);title('Adaptation Curve of SSA Optimization Search/MSE ')
%% 利用寻优得到的参数重新训练lssvm
disp('寻优得到的参数分别是：')
gam=x(1)
sig2=x(2)

model=initlssvm(train_x,train_y,typeID,gam,sig2,kernelnamescell);
model=trainlssvm(model);
y_pre_test=simlssvm(model,test_x);

% 反归一化
predict_value=mapminmax('reverse',y_pre_test',mappingy);
true_value=mapminmax('reverse',test_y',mappingy);
save ssa_lssvm predict_value true_value
disp('结果分析')
rmse=sqrt(mean((true_value-predict_value).^2));
disp(['根均方差(RMSE)：',num2str(rmse)])

mae=mean(abs(true_value-predict_value));
disp(['平均绝对误差（MAE）：',num2str(mae)])

mape=mean(abs(true_value-predict_value)/true_value);
disp(['平均相对百分误差（MAPE）：',num2str(mape*100),'%'])


 
fprintf('\n')


figure
plot(true_value,'-*','linewidth',1.2)
hold on
plot(predict_value,'-s','linewidth',1.2)
legend('实际值','预测值')
grid on
title('SSA-LSSVM')
