module Bouncing_Circular_Ball #(
    parameter WIDTH    = 96,
    parameter HEIGHT   = 64,
    parameter BALLSIZE = 6,
    parameter BORDER   = 2
)(
    input  wire clk,
    input  wire reset,
    input  wire [12:0] pixel_index,
    output reg  [15:0] pixel_data
);
    // Color palette for the ball (add as many as you like)
    localparam integer NUM_COLORS = 6;
    reg [2:0] color_index;
    reg [15:0] ball_colors [0:NUM_COLORS-1];
    initial begin
        ball_colors[0] = 16'hF800; // Red
        ball_colors[1] = 16'h07E0; // Green
        ball_colors[2] = 16'h001F; // Blue
        ball_colors[3] = 16'hFFE0; // Yellow
        ball_colors[4] = 16'hF81F; // Magenta
        ball_colors[5] = 16'h07FF; // Cyan
    end

    localparam [15:0] BORDER_COLOR = 16'hFFFF; // White
    localparam [15:0] BG_COLOR     = 16'h0000; // Black

    // Ball state
    reg [6:0] x_ball, y_ball;
    reg signed [7:0] dx, dy;

    // Animation timing
    reg [21:0] frame_div;
    reg tick;

    // Frame divider for animation speed
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            frame_div <= 0;
            tick <= 0;
        end else begin
            if (frame_div == 250000) begin // Adjust for speed (higher = slower)
                tick <= 1;
                frame_div <= 0;
            end else begin
                tick <= 0;
                frame_div <= frame_div + 1;
            end
        end
    end

    // Ball movement boundaries (center must stay inside inner rectangle)
    wire at_left   = (x_ball <= (BALLSIZE/2) + BORDER);
    wire at_right  = (x_ball >= WIDTH - 1 - (BALLSIZE/2) - BORDER);
    wire at_top    = (y_ball <= (BALLSIZE/2) + BORDER);
    wire at_bottom = (y_ball >= HEIGHT - 1 - (BALLSIZE/2) - BORDER);

    // Ball movement and bouncing logic (with color change)
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            x_ball <= WIDTH/2;
            y_ball <= HEIGHT/2;
            dx <= 1;
            dy <= 1;
            color_index <= 0;
        end else if (tick) begin
            // Bounce and color change on X
            if (at_left && dx < 0) begin
                dx <= -dx;
                x_ball <= (BALLSIZE/2) + BORDER;
                color_index <= color_index + 1;
            end else if (at_right && dx > 0) begin
                dx <= -dx;
                x_ball <= WIDTH - 1 - (BALLSIZE/2) - BORDER;
                color_index <= color_index + 1;
            end else begin
                x_ball <= x_ball + dx;
            end

            // Bounce and color change on Y
            if (at_top && dy < 0) begin
                dy <= -dy;
                y_ball <= (BALLSIZE/2) + BORDER;
                color_index <= color_index + 1;
            end else if (at_bottom && dy > 0) begin
                dy <= -dy;
                y_ball <= HEIGHT - 1 - (BALLSIZE/2) - BORDER;
                color_index <= color_index + 1;
            end else begin
                y_ball <= y_ball + dy;
            end
        end
    end

    // Pixel coordinates
    wire [6:0] x = pixel_index % WIDTH;
    wire [6:0] y = pixel_index / WIDTH;

    // Draw circular ball (centered at x_ball, y_ball)
    localparam BALL_RADIUS = BALLSIZE / 2;
    wire signed [7:0] dx_pix = x - x_ball;
    wire signed [7:0] dy_pix = y - y_ball;
    wire ball_pixel = (dx_pix*dx_pix + dy_pix*dy_pix) <= (BALL_RADIUS * BALL_RADIUS);

    // Draw borders
    wire border_pixel = (x < BORDER) || (x >= WIDTH - BORDER) ||
                        (y < BORDER) || (y >= HEIGHT - BORDER);

    always @(*) begin
        if (border_pixel)
            pixel_data = BORDER_COLOR;
        else if (ball_pixel)
            pixel_data = ball_colors[color_index % NUM_COLORS];
        else
            pixel_data = BG_COLOR;
    end
endmodule

