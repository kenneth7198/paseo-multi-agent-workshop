const test = require('node:test');
const assert = require('node:assert/strict');
const dgram = require('node:dgram');
const { analyzeFrames } = require('../hw-bridge/hw_doctor');
const { encodeOscMessage, createHardwareSoftwareBridge } = require('../hw-bridge/serial_osc_bridge');

test('HW-Doctor: 能精準診斷 I2C 接反、ADC 少接分壓電阻浮接、韌體 delay 過慢與軟硬體欄位不一致', () => {
  const faultFrames = [
    { id: 'c3-01', imuOk: false, g_val: 1.0, rawAdc: 4095 },
    { id: 'c3-01', imuOk: false, g_val: 1.0, rawAdc: 2 },
    { id: 'c3-01', imuOk: false, g_val: 1.0, rawAdc: 4090 },
    { id: 'c3-01', imuOk: false, g_val: 1.0, rawAdc: 0 }
  ];
  const report = analyzeFrames(faultFrames, { port: '/dev/ttyACM0', avgIntervalMs: 240 });
  assert.equal(report.healthy, false);

  const layers = report.findings.map((f) => f.layer);
  assert.ok(layers.includes('HARDWARE_WIRING_I2C'));
  assert.ok(layers.includes('HARDWARE_WIRING_ADC'));
  assert.ok(layers.includes('FIRMWARE_TIMING'));
  assert.ok(layers.includes('SOFTWARE_CONTRACT_MISMATCH'));
});

test('OSC Encoder: 產出符合 TouchDesigner / Max/MSP 規範的 4-byte 對齊二進位 OSC 封包', () => {
  const buf = encodeOscMessage('/wearable/c3-01/impactG', [2.5]);
  assert.equal(buf.length % 4, 0);
  assert.ok(buf.subarray(0, 24).toString('utf8').startsWith('/wearable/c3-01/impactG'));
  const floatVal = buf.readFloatBE(buf.length - 4);
  assert.equal(floatVal, 2.5);
});

test('End-to-End 軟硬體雙向閉環：ESP32-C3 硬體封包 -> 橋接器 -> TouchDesigner OSC & 電腦反向控燈回傳硬體', async () => {
  // 1. 建立模擬 TouchDesigner OSC In CHOP 的 UDP 接收端
  const tdOscSocket = dgram.createSocket('udp4');
  const receivedOsc = [];
  tdOscSocket.on('message', (msg) => receivedOsc.push(msg));
  await new Promise((r) => tdOscSocket.bind(0, '127.0.0.1', r));
  const oscPort = tdOscSocket.address().port;

  // 2. 啟動軟硬體橋接器 (動態分配連接埠)
  const bridge = createHardwareSoftwareBridge({ udpPort: 0, oscPort });
  const { httpPort, udpPort } = await bridge.start(0);

  // 3. 建立模擬實體 ESP32-C3 的雙向 UDP 節點
  const esp32Socket = dgram.createSocket('udp4');
  const commandsReceivedByEsp32 = [];
  esp32Socket.on('message', (msg) => commandsReceivedByEsp32.push(msg.toString('utf8').trim()));
  await new Promise((r) => esp32Socket.bind(0, '127.0.0.1', r));

  try {
    // A. 硬體 -> 軟體 -> TouchDesigner OSC
    const hwLine = JSON.stringify({
      id: 'c3-01',
      imuOk: true,
      impactG: 2.75,
      flex: 0.65,
      btn: 1
    });
    await new Promise((resolve) =>
      esp32Socket.send(Buffer.from(hwLine + '\n'), udpPort, '127.0.0.1', resolve)
    );

    // 等待 UDP 傳遞
    await new Promise((r) => setTimeout(r, 80));
    assert.ok(receivedOsc.length >= 3, 'TouchDesigner 應收到 impactG, flex, btn 三個 OSC 通道');

    const impactPacket = receivedOsc.find((b) => b.toString('utf8').includes('impactG'));
    assert.ok(impactPacket);
    assert.ok(Math.abs(impactPacket.readFloatBE(impactPacket.length - 4) - 2.75) < 0.001);

    // B. 舞台軟體 -> 橋接器 -> 反向點亮實體 ESP32-C3 燈條與震動馬達
    const cueRes = await fetch(`http://127.0.0.1:${httpPort}/api/command`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ cmd: 'CUE', r: 255, g: 160, b: 20, vibeMs: 120 })
    });
    assert.equal(cueRes.status, 200);

    await new Promise((r) => setTimeout(r, 80));
    assert.equal(commandsReceivedByEsp32.length, 1, '實體 ESP32-C3 應收到電腦反向送回的控燈指令');
    const parsedCmd = JSON.parse(commandsReceivedByEsp32[0]);
    assert.equal(parsedCmd.cmd, 'CUE');
    assert.equal(parsedCmd.r, 255);
    assert.equal(parsedCmd.vibeMs, 120);
  } finally {
    await new Promise((r) => esp32Socket.close(() => r()));
    await new Promise((r) => tdOscSocket.close(() => r()));
    await bridge.close();
  }
});
