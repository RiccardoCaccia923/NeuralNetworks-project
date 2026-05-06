function graphic_sym_cartpole(params,X_data,U_data,Ts)

figure('Name', 'Simulazione Visiva Cart-Pole', 'Color', 'w');

% beam
L_draw = params.l; 

% cart
cart_width = 0.8;
cart_height = 0.4;

step_animation = 1; 

for k = 1:step_animation:length(U_data)

    p = X_data(1, k);       % Position
    theta = X_data(3, k);   % Angle

    % pendulum pivot
    x_pivot = p;
    y_pivot = cart_height; 

    % pendulum tip
    x_tip = x_pivot + L_draw * sin(theta);
    y_tip = y_pivot + L_draw * cos(theta);

    clf;
    hold on;
    grid on;

    % 1. draw binary for cart
    plot([p-500, p+500], [0, 0], 'k', 'LineWidth', 2);

    % 2. draw cart
    % La sintassi è: [x_basso_sinistra, y_basso_sinistra, larghezza, altezza]
    rectangle('Position', [p - cart_width/2, 0.08, cart_width, cart_height], ...
              'FaceColor', [0.2 0.6 0.8], 'Curvature', 0.2);
    plot(p - cart_width/2, 0.1, 'ko', 'MarkerSize', 13, 'MarkerFaceColor', [0.2 0.6 0.8]);
    plot(p + cart_width/2, 0.1, 'ko', 'MarkerSize', 13, 'MarkerFaceColor', [0.2 0.6 0.8]);

    % 3. draw pendulum pivot
    plot(x_pivot, y_pivot, 'ko', 'MarkerSize', 6, 'MarkerFaceColor', 'k');

    % 4. draw pendulum beam
    plot([x_pivot, x_tip], [y_pivot, y_tip], 'r', 'LineWidth', 3);

    % 5. draw pendulum tip
    plot(x_tip, y_tip, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');

    % visual
    axis([p-3, p+3, -L_draw-0.5, L_draw+1.5]);
    % axis([-10, 10, -L_disegno-0.5, L_disegno+1.5]);
    % axis equal;

    title(sprintf('Cart-Pole simulation | Time: %.2f s', k * Ts));
    xlabel('Posizione (m)');
    ylabel('Altezza (m)');

    % graphic update
    drawnow;
end