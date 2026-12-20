import java.net.*;

public class UDPServer {
  public static void main(String[] args) throws Exception {
    DatagramSocket server = new DatagramSocket(new InetSocketAddress("127.0.0.1", 8080));
    System.out.println("UDP server listening on port 8080...");

    // Get data from client
    byte[] buffer = new byte[1024];
    DatagramPacket packet = new DatagramPacket(buffer, buffer.length);
    server.receive(packet);

    // Display received message
    String data = new String(packet.getData(), 0, packet.getLength());
    System.out.println("Client: " + data);

    // Send reply
    byte[] response = "Hello from UDP server!".getBytes();
    DatagramPacket reply =
        new DatagramPacket(response, response.length, packet.getAddress(), packet.getPort());

    server.send(reply);
    server.close();
  }
}
