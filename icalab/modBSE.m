function [n,t] = modBSE( R )
%%% improved by PAHUY 27 02 2007
%%- n vecto truc giao, t la mot cot cua A

[N M K] = size(R);
if M ~= N
    return;
end
t = randn(N,1); t = t / norm(t);   % assume no prior knowledge for t, n and d
n = [zeros(N, 1)];
d = randn(K,1); d = d / norm(d);

r = zeros(N, K);    % R*n
e2 = zeros(N*K,1);    % R*n - d*t
J = zeros(1, 100);  % 100 iterations

inv_R = zeros(N, N);
for k = 1 : K
    inv_R = inv_R + R(:, :, k)*R(:, :, k);
end

inv_R = pinv(inv_R);

RR = reshape(R,[N, N*K])';
d1 = ones(N,1);
for Iter = 1 : 500
    
    e2 = RR * n - kron(d,t);
    J(Iter) = e2'*e2/ (N*K);

    n = inv_R * sum(reshape(kron(d,d1) .* (RR * t),N,K),2);

    r = reshape(RR * n,[N,K]);
    d = r'* t ;
    
    d = d / norm(d);

    t = r*d;
    t = t / norm(t);

end
