<%@ page import="java.sql.*,java.net.InetAddress" contentType="text/html;charset=UTF-8" %>
<%!
  static boolean initialised = false;

  static String esc(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
            .replace("\"", "&quot;").replace("'", "&#39;");
  }

  static synchronized Connection connect() throws Exception {
    Class.forName("com.mysql.cj.jdbc.Driver");
    String url = "jdbc:mysql://" + System.getenv("DB_HOST") + ":3306/" + System.getenv("DB_NAME")
               + "?connectTimeout=5000&socketTimeout=10000";
    Connection c = DriverManager.getConnection(url, System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
    if (!initialised) {
      try (Statement st = c.createStatement()) {
        st.executeUpdate("CREATE TABLE IF NOT EXISTS appointments ("
          + "id INT AUTO_INCREMENT PRIMARY KEY,"
          + "patient_name VARCHAR(100) NOT NULL,"
          + "doctor VARCHAR(50) NOT NULL,"
          + "appt_date DATE NOT NULL,"
          + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
      }
      initialised = true;
    }
    return c;
  }
%>
<%
  request.setCharacterEncoding("UTF-8");
  String message = null;

  if ("POST".equals(request.getMethod())) {
    String patient = request.getParameter("patient");
    String doctor  = request.getParameter("doctor");
    String date    = request.getParameter("date");
    try {
      if (patient == null || patient.trim().isEmpty() || patient.length() > 100
          || doctor == null || doctor.length() > 50 || date == null) {
        message = "Please fill in all fields.";
      } else {
        try (Connection c = connect();
             PreparedStatement ps = c.prepareStatement(
               "INSERT INTO appointments (patient_name, doctor, appt_date) VALUES (?,?,?)")) {
          ps.setString(1, patient.trim());
          ps.setString(2, doctor);
          ps.setDate(3, java.sql.Date.valueOf(date));
          ps.executeUpdate();
        }
        response.sendRedirect("/?saved=1");
        return;
      }
    } catch (IllegalArgumentException e) {
      message = "Invalid date.";
    } catch (Exception e) {
      application.log("Booking failed", e);
      message = "Database unavailable. Please try again.";
    }
  } else if ("1".equals(request.getParameter("saved"))) {
    message = "Appointment booked.";
  }

  String host = "unknown";
  try { host = InetAddress.getLocalHost().getHostName(); } catch (Exception ignored) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>CloudClinic</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 720px; margin: 2rem auto; padding: 0 1rem; color: #1f2933; }
    h1 { margin-bottom: 0; }
    .sub { color: #52606d; margin-top: 0.25rem; }
    form { display: grid; gap: 0.75rem; margin: 1.5rem 0; }
    input, select, button { padding: 0.6rem; font-size: 1rem; }
    button { background: #0b6bcb; color: #fff; border: 0; border-radius: 6px; cursor: pointer; }
    table { width: 100%; border-collapse: collapse; }
    th, td { text-align: left; padding: 0.5rem; border-bottom: 1px solid #e4e7eb; }
    .msg { padding: 0.6rem; background: #e3f8ff; border-radius: 6px; }
    .foot { margin-top: 2rem; font-size: 0.85rem; color: #7b8794; }
  </style>
</head>
<body>
  <h1>CloudClinic</h1>
  <p class="sub">Appointment booking on a highly available 3-tier AWS architecture</p>

  <% if (message != null) { %><p class="msg"><%= esc(message) %></p><% } %>

  <form method="post" action="/">
    <input name="patient" placeholder="Patient name" maxlength="100" required>
    <select name="doctor">
      <option>Dr. Sharma (General)</option>
      <option>Dr. Iyer (Pediatrics)</option>
      <option>Dr. Rao (Cardiology)</option>
    </select>
    <input type="date" name="date" required>
    <button type="submit">Book appointment</button>
  </form>

  <h2>Latest appointments</h2>
  <table>
    <tr><th>#</th><th>Patient</th><th>Doctor</th><th>Date</th></tr>
    <%
      try (Connection c = connect();
           Statement st = c.createStatement();
           ResultSet rs = st.executeQuery(
             "SELECT id, patient_name, doctor, appt_date FROM appointments ORDER BY id DESC LIMIT 20")) {
        while (rs.next()) {
    %>
    <tr>
      <td><%= rs.getInt("id") %></td>
      <td><%= esc(rs.getString("patient_name")) %></td>
      <td><%= esc(rs.getString("doctor")) %></td>
      <td><%= rs.getDate("appt_date") %></td>
    </tr>
    <%
        }
      } catch (Exception e) {
        application.log("Listing failed", e);
    %>
    <tr><td colspan="4">Database unavailable.</td></tr>
    <% } %>
  </table>

  <p class="foot">Served by app instance: <strong><%= esc(host) %></strong> (refresh to see load balancing)</p>
</body>
</html>
