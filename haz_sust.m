%% haz_sust
% computes sustainable hazard rate in steady state std DEB model

%%
function [h_B info] = haz_sust(nm)
% created 2026/12/14 by Bas Kooijman

%% Syntax
% [h_B info] = <../haz_sust *haz_sust*>(nm)

%% Description
% computes hazard rate in steady state std DEB model for r_N=0 (females only). Accounts for thinning and ageing
%
% Input:
%
%  * nm: string with valid AmP name for std model
%
% Output: 
%
%  * h_B: hazard rate such that r_N=0.
%  * info: boolean for success (1) or failure (0)

%% Example of use
% haz_sust('Somniosus_microcephalus')

var = read_stat(nm,{'T','g','k','v_Hp','l_b','r_B','a_b','a_p','R_i','h_W','a_m'});
model = read_stat(nm,'model'); strcmp(model,{'std','stf'});
if ~any(strcmp(model,{'std','stf'}))
  fprintf('Warning from haz_sust: %s follows the %s model, not the std or stf model\n', nm, model);
  h_B = []; info = 0; return 
end
p.T = var(1); p.g = var(2); p.k = var(3); p.v_Hp = var(4); p.l_b = var(5); 
p.r_B = var(6); p.t_p = var(8)-var(7); p.R_m = var(9); p.h_W = var(10); p.a_m = var(11);

fn = @(h) integral(@(t) charEq(t, h, p), p.t_p, Inf, 'ArrayValued',true) - 1; % scalar t, because of nested integral
[h_B, info] = nmfzero(fn, 0); % 1/d

if ~info && fn(0)< 0
  fprintf('Warning from haz_sust: %s fails to handle the thinning regime\n', nm);
  return
end

% plotting survivors
  figure
  n=100; t = linspace(0,p.a_m,n)';
  S_T = (p.l_b./(1 - (1 - p.l_b) * exp(-p.r_B * t))).^2; % -, thinning
  S_AT = exp(-(t*p.h_W).^3) .* S_T; % -, ageing, thinning
  S_BAT = exp(-t*h_B) .* S_AT; % -, survival prob: background, ageing, thinning
  plot(t,log10(S_BAT),'-b', t,log10(S_AT),':b', 'LineWidth',2)
  xlabel('time since birth, d'); ylabel('_{10}log survivor probability')
  title(['\it ', strrep(nm,'_',' ')], 'FontSize',15, 'FontWeight','normal'); 
  set(gca, 'FontSize', 15, 'Box','on'); grid(gca,'on');
  
end

function val = charEq(t, h_B, p)
  vars_pull(p);
  l = 1 - (1 - l_b) * exp(-r_B * t); % -, scaled length
  R = R_m * (l.^2 .* (g + l)/ (g + 1) - k * v_Hp)/ (1 - k * v_Hp); % 1/d, reprod rate
  S = exp(-t*h_B) .* exp(-(t*h_W).^3) .* (l_b/l)^2; % -, survival prob: background, ageing, thinning
  val = R.*S;
end

function val = fun(s,p)
  l = 1 - (1 - p.l_b) * exp(-p.r_B * s); % -, scaled length
  val = 2 * p.r_B * (1./l - 1);
end