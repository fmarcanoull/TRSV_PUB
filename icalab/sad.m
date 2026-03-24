function [W, Y] = SAD(X,K,noex)

% coded by Phan Anh Huy _ 28022007

if ~exist('K') | isempty(K)
    K = 30;
end


if length(K) ==1 
    K = 1:K;
end
K(K==0) = [];

if ~exist('noex') | isempty(noex)
    noex = 1;
end

[m,T] = size(X);
noex = min(noex, m);

%
X=X-kron(mean(X')',ones(1,T)); % zero mean
%%%% whitening
[UU,S,VV]=svd(X',0);
Q= pinv(S)*VV';
X=Q*X;


V = zeros(noex,m);
% Rtemp = R;
Xtemp = X;
B = eye(m);
Y = zeros(noex,T);
for k = 1: noex
    Rtemp = corrmixture(Xtemp,K);
    [Vt,t] = modBSE( Rtemp );  % estimate one row vector of demixing matrix
    Y(k,:) = Vt' * Xtemp;
    V(k,:) = Vt'*B;

    %%% Find m-k vectors orthogonal to t _ P.A. Huy
    v = [t(1)-1,t(2:end)'];         %%% (note: norm(t) == 1, therefor,  t(1) - norm(t) <- t(1) -1
    if ~any(v)
        v = [t(1)+1,t(2:end)'];         %%% (note: norm(t) == 1, therefor,  t(1) - norm(t) <- t(1) -1
    end
    H = eye(m-k+1) - 2*v'*v / (v*v');
    Xtemp = H(2:end,:) * Xtemp;    
    B = H(2:end,:) * B;
    %%
end

W = V * Q;

% W = V' * Q;

function R = corrmixture(X,K)
[m,T] = size(X);
R = zeros(m, m, length(K));     % the correlation matrix estimate
for k=K,
    Rxp=X(:,k:T)*X(:,1:T-k+1)'/(T-k+1);
    R(:,:,k)= (Rxp+Rxp')/2;
end;