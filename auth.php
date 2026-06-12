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

// Cek Koneksi
if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Koneksi database gagal"]);
    exit;
}

// Menangkap parameter 'type'
$type = $_POST['type'] ?? '';

// --- LOGIKA REGISTER ---
if ($type == 'register') {
    $username = mysqli_real_escape_string($conn, $_POST['username'] ?? '');
    $email    = mysqli_real_escape_string($conn, $_POST['email'] ?? '');
    $password = mysqli_real_escape_string($conn, $_POST['password'] ?? '');

    if (empty($username) || empty($password) || empty($email)) {
        echo json_encode(["status" => "error", "message" => "Username, Email, & Password wajib diisi"]);
        exit;
    }

    $check = $conn->query("SELECT id_user FROM tb_users WHERE username = '$username'");
    if ($check->num_rows > 0) {
        echo json_encode(["status" => "exists", "message" => "Username sudah digunakan"]);
    } else {
        $sql = "INSERT INTO tb_users (username, email, password) VALUES ('$username', '$email', '$password')";
        
        if ($conn->query($sql) === TRUE) {
            echo json_encode(["status" => "success", "message" => "Registrasi berhasil"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Gagal simpan: " . $conn->error]);
        }
    }
}

// --- LOGIKA LOGIN ---
else if ($type == 'login') {
    $username = mysqli_real_escape_string($conn, $_POST['username'] ?? '');
    $password = mysqli_real_escape_string($conn, $_POST['password'] ?? '');

    if (empty($username) || empty($password)) {
        echo json_encode(["status" => "error", "message" => "Harap isi username dan password"]);
        exit;
    }

    $result = $conn->query("SELECT * FROM tb_users WHERE username = '$username'");
    
    if ($result->num_rows > 0) {
        $user = $result->fetch_assoc();
        
        if ($password == $user['password']) {
            echo json_encode([
                "status" => "success",
                "message" => "Login berhasil",
                "user" => [
                    "id" => $user['id_user'],
                    "username" => $user['username'],
                    "email" => $user['email']
                ]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Password salah"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Username tidak ditemukan"]);
    }
}

else {
    echo json_encode(["status" => "error", "message" => "Tipe request tidak valid"]);
}

$conn->close();
?>