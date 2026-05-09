% %--------------- Preparation
clear all;
close all;
clc;
%% 导入数据
ff=xlsread('data2.xlsx','Sheet1','B2:B193'); 
ff=ff';
data=ff;
len=length(data);
f=data(1:len);
% Time Domain 0 to T
T = 192;
fs = 1/T;
t = (1:T)/T;
freqs = 2*pi*(t-0.5-1/T)/(fs);
%--------- some sample parameters forVMD：对于VMD样品参数进行设置---------------
alpha = 2000;      % moderate bandwidth constraint：适度的带宽约束/惩罚因子
tau = 0;           % noise-tolerance (no strict fidelity enforcement)：噪声容限（没有严格的保真度执行）
K = 10;             % modes：分解的模态数
DC = 0;            % no DC part imposed：无直流部分
init = 1;          % initialize omegas uniformly  ：omegas的均匀初始化?
tol = 1e-7;         
%--------------- Run actual VMD code
[u, u_hat, omega] = VMD(f, alpha, tau, K, DC, init, tol);
subplot(size(u,1)+1,2,1);
plot(f,'k-','linewidth',1.2);grid on;
title('VMD分解');
subplot(size(u,1)+1,2,2);
plot(freqs,abs(fft(f)),'b-','linewidth',1.2);grid on;
title('对应频谱');
for i = 2:size(u,1)+1
    subplot(size(u,1)+1,2,i*2-1);
    plot(t,u(i-1,:),'k');grid on;
    subplot(size(u,1)+1,2,i*2);
    plot(freqs,abs(fft(u(i-1,:))),'r-','linewidth',1.2);grid on;
end
 