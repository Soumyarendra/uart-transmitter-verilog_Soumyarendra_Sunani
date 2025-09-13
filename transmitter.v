// Code your design here
module transmitter #(parameter system_clock=50000000,parameter baudrate=9600)
  (
  input wire clk ,
    input [7:0] data_in,
    input start,
    input reset ,
    output reg tx,
    output reg busy 
  );
  
  localparam integer baudtick = (system_clock/baudrate);
  reg tick_ind;
  reg [7:0] load_reg;
  reg [15:0] counter;
  reg [2:0]index;
  //wire [2:0] index_buf;
  typedef enum bit [1:0] {IDLE=2'b00,START =2'b01,TRANSFER=2'b10,STOP=2'b11} state;
     state current_state,next_state;
  //baudrate generator
  always @(posedge clk or posedge reset)
  
    begin 
      if (reset)
        begin
          counter <= 0;
          tick_ind<=0;
          end
      else if (counter < baudtick-1)
        begin
          counter <= counter+1;
          tick_ind <=0;
         end
      else if (counter == (baudtick-1))
        begin 
          counter <=0;
          tick_ind<=1;
         end
      
    end
  
  // jumping of next state logic
  
  always @(posedge clk or posedge reset)
    begin
      if (reset)
        begin
          current_state<=IDLE;
        end
      else if (tick_ind)
        
            begin
              current_state<=next_state;
            end
          
      
        end 
  
  // now next state calculation logic according to inputs
  
  always @(*))
    begin
      case(current_state)
            
           IDLE : next_state = start?START:IDLE;
           START : next_state = TRANSFER ;
        TRANSFER :next_state = (index==3'b111)?STOP:TRANSFER;
            STOP : next_state = IDLE; 
            default :   next_state =current_state;       
             
          endcase
    end  
  
  // now set the output in every STATE
  
  always @(posedge clk or posedge reset)
   
    begin
      if (reset)
        begin 
          //current_state<=IDLE;
          tx<=1'b1;
          busy<=1'b0;
          load_reg<=8'b 00000000;
          index <= 3'b 000;
          // index_buf <= index;
         end
      
      else if(tick_ind==1)
           
            begin
          
              case(current_state)
           
            IDLE:begin
            
              tx<=1'b1;
              busy<=1'b0;
              load_reg<=8'b 00000000;
              index <= 3'b000;
             // index_buf = 3'b000 ;
      
            end
            
            START : begin tx<=1'b0;
                    busy<=1'b1;
                    load_reg<=data_in;
                    index <= 3'b000;
                    //index_buf = index;
                    end
            
            TRANSFER : begin
              
              tx <= load_reg[index];
              busy <=1'b1;
              index <= index+1;
            //  index_buf = index;
              
                        end
               STOP : begin 
                 tx <= 1'b1;
                 busy <= 1'b0;
                 index <= 3'b000;
             //    index_buf = index;
               end 
            default begin
              tx <= 1'b1;
              busy <= 1'b0;
              index  <= 3'b000;
              //index_buf = index;
            end
            
            
          endcase
           
            end 
      
    end
  
  
endmodule
