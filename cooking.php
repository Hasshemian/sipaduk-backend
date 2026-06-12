<?php
header('Content-Type: application/json');

// =====================================================
// DATABASE CONFIGURATION (DYNAMIC FOR CLOUD)
// =====================================================
$host = $_ENV['DB_HOST'] ?? "localhost";
$user = $_ENV['DB_USER'] ?? "root";
$pass = $_ENV['DB_PASS'] ?? "";
$db   = $_ENV['DB_NAME'] ?? "db_sipaduk";
$port = isset($_ENV['DB_PORT']) ? (int)$_ENV['DB_PORT'] : 3306;

$conn = new mysqli($host, $user, $pass, $db, $port);

if ($conn->connect_error) {
    echo json_encode([
        "status" => "error",
        "message" => "Koneksi database gagal"
    ]);
    exit;
}

// =====================================================
// REQUEST TYPE
// =====================================================
$type = $_REQUEST['type'] ?? '';

// =====================================================
// 1. UPDATE SENSOR DARI STM32 / ESP (FIXED REALTIME CONTROL)
// =====================================================
if ($type == 'update_sensor') {

    $berat = isset($_REQUEST['berat']) ? (float)$_REQUEST['berat'] : 0.0;
    $suhu  = isset($_REQUEST['suhu']) ? (float)$_REQUEST['suhu'] : 0.0;
    $speed = isset($_REQUEST['speed']) ? (float)$_REQUEST['speed'] : 0.0;

    $cekSetup = $conn->query("SELECT id_setup, status_proses FROM tb_cooking_setup ORDER BY id_setup DESC LIMIT 1");
    $status_proses = 0; 

    if ($cekSetup && $cekSetup->num_rows > 0) {
        $rowSetup = $cekSetup->fetch_assoc();
        $id_setup = (int)$rowSetup['id_setup']; 
        $status_proses = (int)$rowSetup['status_proses']; 
    } else {
        $id_setup = isset($_REQUEST['id_setup']) ? (int)$_REQUEST['id_setup'] : 1;
    }

    // INSERT HISTORY MONITORING
    $sql = "INSERT INTO tb_monitoring (id_setup, berat_sensor, suhu_sensor, kecepatan_motor, waktu_ambil) 
            VALUES ($id_setup, $berat, $suhu, $speed, NOW())";

    if ($conn->query($sql) === TRUE) {

        // UPDATE BERAT REALTIME DI COOKING SETUP
        $updateRealtime = "UPDATE tb_cooking_setup SET berat_realtime_setup = $berat WHERE id_setup = $id_setup";

        if ($conn->query($updateRealtime) === TRUE) {
            echo json_encode([
                "status" => "success",
                "message" => "Data tb_monitoring dan tb_cooking_setup berhasil disinkronkan",
                "id_setup_aktif" => $id_setup,
                "berat_sekarang" => $berat,
                "kecepatan_rps" => $speed,
                "status_proses" => $status_proses
            ]);
        } else {
            echo json_encode([
                "status" => "error",
                "message" => "Gagal update tb_cooking_setup: " . $conn->error
            ]);
        }

    } else {
        echo json_encode([
            "status" => "error",
            "message" => "Gagal insert tb_monitoring: " . $conn->error
        ]);
    }
}

// =====================================================
// 2. START COOKING (Dari Flutter)
// =====================================================
else if ($type == 'start_cooking') {

    $menu_pilihan = $_REQUEST['menu'] ?? '';
    $berat_input  = isset($_REQUEST['target_weight']) ? (float)$_REQUEST['target_weight'] : 0.0;
    $id_user      = 1;

    $sql = "INSERT INTO tb_cooking_setup (id_user, menu_pilihan, berat_awal_input, berat_realtime_setup, waktu_mulai, status_proses) 
            VALUES ('$id_user', '$menu_pilihan', $berat_input, 0.0, NOW(), 1)";

    if ($conn->query($sql) === TRUE) {
        echo json_encode([
            "status" => "success",
            "id_setup" => $conn->insert_id,
            "message" => "Setup disimpan, instruksi relay AKTIF"
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => $conn->error
        ]);
    }
}

// =====================================================
// 3. GET MONITORING (Untuk Tampilan Grafik/Teks Flutter)
// =====================================================
else if ($type == 'get_monitoring') {

    $sql = "SELECT m.berat_sensor, m.suhu_sensor, m.kecepatan_motor, m.waktu_ambil, s.status_proses
            FROM tb_monitoring m
            LEFT JOIN tb_cooking_setup s ON m.id_setup = s.id_setup
            ORDER BY m.id_log DESC LIMIT 1";

    $result = $conn->query($sql);

    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        $is_active = isset($row['status_proses']) ? (int)$row['status_proses'] : 1;

        echo json_encode([
            "status" => "success",
            "berat" => (float)$row['berat_sensor'],
            "suhu" => (float)$row['suhu_sensor'],
            "speed" => $is_active === 1 ? (float)$row['kecepatan_motor'] : 0.0,
            "waktu" => $row['waktu_ambil']
        ]);
    } else {
        echo json_encode([
            "status" => "empty",
            "berat" => 0,
            "suhu" => 0,
            "speed" => 0
        ]);
    }
}

// =====================================================
// 4. LIVE WEIGHT
// =====================================================
else if ($type == 'get_live_weight') {

    $sql = "SELECT berat_realtime_setup FROM tb_cooking_setup ORDER BY id_setup DESC LIMIT 1";
    $result = $conn->query($sql);

    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        echo json_encode([
            "status" => "success",
            "berat" => (float)$row['berat_realtime_setup']
        ]);
    } else {
        echo json_encode([
            "status" => "success",
            "berat" => 0
        ]);
    }
}

// =====================================================
// 5. CEK RELAY (Polling)
// =====================================================
else if ($type == 'cek_relay') {
    $sql = "SELECT status_proses FROM tb_cooking_setup ORDER BY id_setup DESC LIMIT 1";
    $result = $conn->query($sql);
    
    if ($result && $result->num_rows > 0) {
        $row = $result->fetch_assoc();
        echo json_encode([
            "status" => "success",
            "relay" => (int)($row['status_proses'] ?? 0)
        ]);
    } else {
        echo json_encode([
            "status" => "success",
            "relay" => 0
        ]);
    }
}

// =====================================================
// 6. STOP COOKING (Dari Flutter)
// =====================================================
else if ($type == 'stop_cooking') {
    $sql = "UPDATE tb_cooking_setup SET status_proses = 0 ORDER BY id_setup DESC LIMIT 1";
    
    if ($conn->query($sql) === TRUE) {
        echo json_encode([
            "status" => "success",
            "message" => "Proses dihentikan, instruksi relay MATI"
        ]);
    } else {
        echo json_encode([
            "status" => "error",
            "message" => $conn->error
        ]);
    }
}

else {
    echo json_encode([
        "status" => "error",
        "message" => "Type tidak valid"
    ]);
}

$conn->close();
?>