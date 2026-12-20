import java.io.*;
import java.net.*;

public class TCPServer {
  public static void main(String[] args) throws Exception {
    ServerSocket server = new ServerSocket(8080);
    System.out.println("TCP Server listening on port 8080...");
    Socket socket = server.accept();

    BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream()));
    PrintWriter out = new PrintWriter(socket.getOutputStream(), true);

    String message = in.readLine();
    System.out.println("Client: " + message);
    out.println("Hello from TCP Server!");

    socket.close();
    server.close();
  }
}
