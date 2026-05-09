clc;clear;format compact;close all;tic
rng('default')
addpath(genpath('LSSVMlabv1_8'));
%% 数据预处理
%%
% data=xlsread('data.xlsx','B2:E193');%%多位预测，默认最后一列为输出，前面列为输入
data=xlsread('data3.xlsx','Sheet3','F2:F1439');%%单维预测，只有一列数据，每列数据独立
figure;plot(data(:,end),'-*','linewidth',3);title('原始');grid on;ylabel('价格')
alpha = 2000;        % moderate bandwidth constraint
tau = 0;            % noise-tolerance (no strict fidelity enforcement)
K = 35;              % 10 modes
DC = 0;             % no DC part imposed
init = 1;           % initialize omegas uniformly
tol = 1e-7;
[imf, u_hat, omega] = VMD(data(:,end), alpha, tau, K, DC, init, tol);

figure
for i =1:size(imf,1)
    subplot(size(imf,1),1,i)
    plot(imf(i,:),'linewidth',1.2)
    ylabel(['imf',num2str(i)])
end
ylabel('残余')
suptitle('VMD')

c=size(imf,1);
pre_result=[];
true_result=[];
%% 对每个分量建模
for i=1:c
disp(['对第',num2str(i),'个分量建模'])
[x,y]=data_process([data(:,1:end-1) imf(i,:)'],12);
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
%%
typeID='function estimation';
kernelnamescell='RBF_kernel';
[x,trace]=ssa_lssvm(typeID,kernelnamescell,train_x,train_y,test_x,test_y);
gam=x(1);
sig2=x(2);
model=initlssvm(train_x,train_y,typeID,gam,sig2,kernelnamescell);
model=trainlssvm(model);
pred=simlssvm(model,test_x);
pre_value=mapminmax('reverse',pred',mappingy);
true_value=mapminmax('reverse',test_y',mappingy);
pre_result=[pre_result;pre_value];
true_result=[true_result;true_value];
end
%% 各分量预测的结果相加
true_value=sum(true_result);
predict_value=sum(pre_result);
save vmd_ssa_lssvm predict_value true_value

%%
load vmd_ssa_lssvm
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
ylabel("氧化镨价格/ 元/公斤")
xlabel("data")
legend('实际值','预测值')
grid on
title('VMD-SSA-LSSVM')
