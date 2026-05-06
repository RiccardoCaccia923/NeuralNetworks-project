%%%% INVERSE PENDULUM %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
close all
clear
clc

% physical parameters
params.M = 1;
params.m = 0.5;   
params.l = 0.8;   
params.b = 0.1;

% simulation parameters
Ts = 0.05;           
T_sim = 100;        
N_steps = T_sim / Ts; 


% pre-allocation
U_data = zeros(1, N_steps); % Input: Force on kart
X_data = zeros(4, N_steps); % States: [p;pdot;theta; theta_dot]

% inital condition
x_step = [0;0;pi/4;0];

for k = 1 : N_steps
    
    % random between -2 e 2 Nm
    if mod(k, 10) == 1 
        u_step = -2 + 4 * rand(); 
    end

    U_data(k) = u_step;
    X_data(:, k) = x_step;

    t_span = [0, Ts];
    
    [~, x_sim] = ode45(@(t,x) cartpole_dyn(t, x, u_step, params), t_span, x_step);
    
    x_step = x_sim(end, :)';
end

%% plot
figure;
subplot(3,1,1);
plot(U_data, 'LineWidth', 1.5);
title('Input u Force ');
ylabel('N');

subplot(3,1,2);
plot(X_data(1,:), 'LineWidth', 1.5, 'Color', 'r');
title('\bf{State $x_1$: Cart Position}','Interpreter','latex');
ylabel('m');

subplot(3,1,3);
plot(X_data(2,:), 'LineWidth', 1.5, 'Color', 'g');
title('\bf{State $x_2$: Cart Velocity}','Interpreter','latex');
ylabel('m/s');
xlabel('sampling steps (k)');


figure;
subplot(3,1,1);
plot(U_data, 'LineWidth', 1.5);
title('\bf{Input u: Force}');
ylabel('Nm');

subplot(3,1,2);
plot(X_data(3,:), 'LineWidth', 1.5, 'Color', 'r');
title('\bf{State $x_3$: Angle $\theta$}','Interpreter','latex');
ylabel('rad');

subplot(3,1,3);
plot(X_data(4,:), 'LineWidth', 1.5, 'Color', 'g');
title('\bf{State $x_4$: Ang Vel $\omega$}','Interpreter','latex');
ylabel('rad/s');
xlabel('sampling steps (k)');


%% 5. Cart-Pole graphic animation

graphic_sym_cartpole(params,X_data,U_data,Ts)


%% 6. Prepare the data for la Neural Network
p_dot     = X_data(2, 1:end-1); % cart velocity
theta     = X_data(3, 1:end-1); % angle
theta_dot = X_data(4, 1:end-1); % angular velocity
u_in      = U_data(1:end-1);    % input force

% 2. create a smart input vector for the network
% - position is not relevant for the dynamics so is removed
% - put sin and cos to acoid ambiguities
Input_NN = [p_dot; sin(theta); cos(theta); theta_dot; u_in];

% 3. target are the states variations (Delta X) 
Target_NN = X_data(:, 2:end) - X_data(:, 1:end-1);

% security check
Target_NN(isnan(Target_NN)) = 0;
Input_NN(isnan(Input_NN)) = 0;

%% 7. Creation and Training of the Network
% 1. architecture
hidden_neurons = [64, 32];
net = fitnet(hidden_neurons);

% 2. dataset division
net.divideParam.trainRatio = 0.70; % 70% learning
net.divideParam.valRatio = 0.15;   % 15% validation - avoid overfitting
net.divideParam.testRatio = 0.15;  % 15% test

net.trainParam.goal = 1e-6; % treshold on 

% 3. training - Levenberg-Marquardt ('trainlm')
net.trainParam.showWindow = true; 

% 4. training
disp('Starting the network training...');
[net, tr] = train(net, Input_NN, Target_NN);
disp('Training completed!');

% 5. performance evaluation (Errore One-Step-Ahead)
% The network will predict the states basing on inputs given to it
Target_pred = net(Input_NN);

% Calcoliamo l'Errore Quadratico Medio (MSE - Mean Squared Error)
errore_mse = perform(net, Target_NN, Target_pred);
fprintf('The Mean Square Error (MSE) on the wole dataset is: %e\n', errore_mse);

%% 8. Free-Run Test 
N_test = length(U_data) - 1; 
X_NN_sim = zeros(4, N_test + 1);

% 1. initial condition: only at step 1 real values
X_NN_sim(:, 1) = X_data(:, 1);

% 2. closed loop cicle
disp('Starting Free-Run Simulation...');
for k = 1:N_test
    
    % predicted variables
    p_dot_k     = X_NN_sim(2, k);
    theta_k     = X_NN_sim(3, k);
    theta_dot_k = X_NN_sim(4, k);
    
    % input U is known
    u_k = U_data(k); 
    
    % prepare the input 
    nn_input_k = [p_dot_k; sin(theta_k); cos(theta_k); theta_dot_k; u_k];
    
    % the network computes the variation (Delta X)
    delta_x = net(nn_input_k);
    
    % update the state
    X_NN_sim(:, k+1) = X_NN_sim(:, k) + delta_x;
end
disp('Simulation completed!')

%% 3. Plot (Real vs Network)
figure('Name', 'Test Free-Run: Physical Model vs Neural Network', 'Color', 'w')

% Angle
subplot(2,1,1)
plot(X_data(3, 1:N_test+1), 'k', 'LineWidth', 2)
hold on
plot(X_NN_sim(3, :), 'r--', 'LineWidth', 1.5)
title('Pendulum Angle(\theta)')
ylabel('rad')
legend('Real (ode45)', 'Predicted (Network)', 'Location', 'best')
grid on

% Position
subplot(2,1,2)
plot(X_data(1, 1:N_test+1), 'k', 'LineWidth', 2)
hold on
plot(X_NN_sim(1, :), 'b--', 'LineWidth', 1.5)
title('Cart Position (p)')
ylabel('m')
xlabel('sampling steps(k)')
legend('Real (ode45)', 'Predicted (Network)', 'Location', 'best')
grid on