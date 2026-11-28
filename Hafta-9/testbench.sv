// ============================================================
// 10. Hafta Laboratuvar Odevi - Testbench
// program_counter (register_8bit kullanan) dogrulama senaryosu
// Saat periyodu: 10 ns (clk her 5 ns'de terslenir)
// Yukselen kenarlar: 5, 15, 25, 35, 45, 55, 65, 75, 85 ns
// ============================================================
`timescale 1ns/1ps

module testbench;

  logic       clk;
  logic       rst;
  logic       en;
  logic       jump_en;
  logic [7:0] jump_addr;
  logic [7:0] pc;

  int hata_sayisi = 0;

  // Test edilen modul
  program_counter dut (
    .clk       (clk),
    .rst       (rst),
    .en        (en),
    .jump_en   (jump_en),
    .jump_addr (jump_addr),
    .pc        (pc)
  );

  // Saat uretimi: 10 ns periyot
  initial clk = 1'b0;
  always #5 clk = ~clk;

  // Beklenen degerle karsilastirma gorevi
  task automatic kontrol(input string olay, input logic [7:0] beklenen);
    if (pc === beklenen)
      $display("%6t ns | %b   %b    %b      %3d     | pc = %3d | beklenen = %3d | DOGRU | %s",
               $time, rst, en, jump_en, jump_addr, pc, beklenen, olay);
    else begin
      $display("%6t ns | %b   %b    %b      %3d     | pc = %3d | beklenen = %3d | HATA  | %s",
               $time, rst, en, jump_en, jump_addr, pc, beklenen, olay);
      hata_sayisi++;
    end
  endtask

  // EPWave icin dalga formu kaydi
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, testbench);
  end

  // Uyaran (stimulus) ve kontroller
  initial begin
    $timeformat(-9, 0, "", 6);   // Zamani ns cinsinden yazdir
    $display("==========================================================================================");
    $display("  Zaman   | rst en jump_en jump_addr | cikis    | beklenen       | durum | aciklama");
    $display("==========================================================================================");

    // 0 - 12 ns: Asenkron reset
    rst = 1; en = 0; jump_en = 0; jump_addr = 8'd0;
    #1  kontrol("Asenkron Reset (baslangic)", 8'd0);
    #9  kontrol("Asenkron Reset (5 ns kenari sonrasi)", 8'd0);
    #2  rst = 0; en = 1;                         // t = 12 ns

    // 1., 2., 3. saat vuruslari: ardisil artis
    #5  kontrol("1. vurus - Ardisil artis (PC + 1)", 8'd1);   // t = 17
    #10 kontrol("2. vurus - Ardisil artis (PC + 1)", 8'd2);   // t = 27
    #10 kontrol("3. vurus - Ardisil artis (PC + 1)", 8'd3);   // t = 37

    // 4. ve 5. vuruslar: duraklatma (en = 0)
    #3  en = 0;                                               // t = 40
    #7  kontrol("4. vurus - Duraklatma (en=0, sabit)", 8'd3); // t = 47
    #10 kontrol("5. vurus - Duraklatma (en=0, sabit)", 8'd3); // t = 57

    // 6. vurus: atlama (jump -> 20)
    #3  en = 1; jump_en = 1; jump_addr = 8'd20;               // t = 60
    #7  kontrol("6. vurus - Atlama (Jump -> 20)", 8'd20);     // t = 67

    // 7. ve 8. vuruslar: yeni adresten artis
    #3  jump_en = 0;                                          // t = 70
    #7  kontrol("7. vurus - Yeni adresten artis", 8'd21);     // t = 77
    #10 kontrol("8. vurus - Yeni adresten artis", 8'd22);     // t = 87

    $display("==========================================================================================");
    if (hata_sayisi == 0)
      $display("SONUC: Tum testler basarili (0 hata).");
    else
      $display("SONUC: %0d hata bulundu.", hata_sayisi);

    #8 $finish;                                               // t = 95
  end

endmodule
