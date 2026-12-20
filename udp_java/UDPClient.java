import java.net.*;

public class UDPClient {
  public static void main(String[] args) throws Exception {
    DatagramSocket sock = new DatagramSocket();
    InetAddress server = InetAddress.getByName("127.0.0.1");

    // Send message
    byte[] message = "Hello from UDP client!".getBytes();
    DatagramPacket packet = new DatagramPacket(message, message.length, server, 8080);
    sock.send(packet);

    // Get response
    byte[] buffer = new byte[1024];
    DatagramPacket response = new DatagramPacket(buffer, buffer.length);
    sock.receive(response);

    // Display response
    String data = new String(response.getData(), 0, response.getLength());
    System.out.println("Server: " + data);

    sock.close();
  }
}
