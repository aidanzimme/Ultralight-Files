% Given parameters
radius = 6.5;  % inches
chord_length = 54;  % inches
num_points = 61;  % Number of points for the arc and straight section

% Generate coordinates and plot
generate_airfoil_coordinates(radius, chord_length, num_points);

function generate_airfoil_coordinates(radius, chord_length, num_points)
    % Calculate the angle for the circular arc (90 degrees upward first)
    theta = linspace(0, pi/2, num_points/6);  % From 0 degrees to 90 degrees
    
    % Calculate the x and y coordinates for the circular arc
    x_arc = radius * (1 - cos(theta));  % Curve upward first
    y_arc = radius * sin(theta);  % Curve upward first
    
    % Calculate the straight section with a negative slope
    % The straight line starts at the end of the arc (x = radius, y = radius)
    % and ends at (chord_length, 0)
    x_straight = linspace(radius, chord_length, num_points/6*5 +1);
    slope = -radius / (chord_length - radius);  % Slope to reach y = 0 at x = chord_length
    y_straight = radius + slope * (x_straight - radius);  % Straight line with negative slope
    
    % Combine the arc and straight section for the top of the airfoil
    x_top = [x_arc, x_straight] / chord_length;
    y_top = [y_arc, y_straight] / chord_length;
    
    % Generate the bottom bar (runs along the x-axis from (0, 0) to (chord_length, 0))
    x_bottom = linspace(0, chord_length, num_points) / chord_length;
    y_bottom = zeros(1, num_points) / chord_length;  % All y-values are 0
    
    % Plot the top and bottom of the airfoil
    figure;
    plot(x_top, y_top, 'b-', 'LineWidth', 2);  % Top of the airfoil
    hold on;
    plot(x_bottom, y_bottom, 'k-', 'LineWidth', 2);  % Bottom bar
    scatter(x_top, y_top, 'r', 'filled');  % Top points
    scatter(x_bottom, y_bottom, 'g', 'filled');  % Bottom points
    xlabel('X Coordinate (inches)');
    ylabel('Y Coordinate (inches)');
    title('Custom Airfoil Shape with Bottom Bar');
    grid on;
    axis equal;
    legend('Top Airfoil', 'Bottom Bar', 'Top Points', 'Bottom Points');
    
    % Print coordinates
    fprintf('AffordaPlane\n')
    fprintf('       61.       61.\n')
    fprintf('\n');
    for i = 1:length(x_top)
        fprintf('  %.6f  %.6f\n', x_top(i), y_top(i));
    end
    
    fprintf('\n\n');
    for i = 1:length(x_bottom)
        fprintf('  %.6f  %.6f\n', x_bottom(i), y_bottom(i));
    end
end