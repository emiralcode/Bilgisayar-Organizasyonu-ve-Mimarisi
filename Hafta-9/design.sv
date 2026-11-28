// ============================================================
// 10. Hafta Laboratuvar Odevi
// 8-Bit Register ve Program Sayaci (Program Counter)
// ============================================================

// ------------------------------------------------------------
// Gorev A: 8-Bit Register (register_8bit)
// rst = 1  -> q asenkron olarak 8'd0 olur
// en  = 1  -> saatin yukselen kenarinda d, q'ya aktarilir
// en  = 0  -> mevcut deger korunur
// ------------------------------------------------------------
module register_8bit (
  input  logic       clk,   // Saat sinyali
  input  logic       rst,   // Asenkron sifirlama
  input  logic       en,    // Yazma yetkisi
  input  logic [7:0] d,     // 8-bit veri girisi
  output logic [7:0] q      // Saklanan 8-bit cikis
);
  always_ff @(posedge clk or posedge rst) begin
    if (rst)     q <= 8'd0;   // Saat beklenmeden sifirlanir
    else if (en) q <= d;      // Yukselen kenarda veri saklanir
  end
endmodule


// ------------------------------------------------------------
// Gorev B: Program Sayaci (program_counter)
// jump_en = 1 -> pc_next = jump_addr
// jump_en = 0 -> pc_next = pc + 1
// Saklama islemi register_8bit ornegi ile yapilir.
// ------------------------------------------------------------
module program_counter (
  input  logic       clk,        // Saat sinyali
  input  logic       rst,        // Asenkron sifirlama
  input  logic       en,         // Sayma / yazma yetkisi
  input  logic       jump_en,    // Atlama secimi
  input  logic [7:0] jump_addr,  // Atlanacak adres
  output logic [7:0] pc          // Program sayaci cikisi
);
  logic [7:0] pc_plus1;   // Toplayici cikisi (pc + 1)
  logic [7:0] pc_next;    // MUX cikisi (sonraki adres)

  // Toplayici: mevcut adrese 1 ekler
  assign pc_plus1 = pc + 8'd1;

  // 2:1 MUX: jump_en ile sonraki adres secilir
  assign pc_next  = jump_en ? jump_addr : pc_plus1;

  // 8-bit register ornekleme (instantiation)
  register_8bit pc_reg (
    .clk (clk),
    .rst (rst),
    .en  (en),
    .d   (pc_next),
    .q   (pc)
  );
endmodule
