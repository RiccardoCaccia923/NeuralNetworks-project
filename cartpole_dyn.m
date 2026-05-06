function dxdt = cartpole_dyn(t, x, u, params)

    M = params.M;
    m = params.m; 
    l = params.l; 
    g = 9.81;        

    p = x(1);       
    p_dot = x(2);  
    theta = x(3);   
    theta_dot = x(4); 

    F = u;

    temp = (F + m * l * theta_dot^2 * sin(theta)) / (M + m);
    
    % angular acc (theta_ddot)
    num_theta = g * sin(theta) - cos(theta) * temp;
    den_theta = l * (4/3 - (m * cos(theta)^2) / (M + m));
    theta_ddot = num_theta / den_theta;
    
    % cart acc (p_ddot)
    p_ddot = temp - (m * l * theta_ddot * cos(theta)) / (M + m);

    % derivatives (d/dt)
    dxdt = [p_dot; p_ddot; theta_dot; theta_ddot];
end