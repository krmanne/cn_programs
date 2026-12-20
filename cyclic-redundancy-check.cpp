#include <bitset>
#include <iostream>

using namespace std;

int bit_length(int n) {
    int length = 0;
    while (n) {
        n >>= 1;
        length++;
    }

    return length;
}

int crc(int message, int polynomial) {
    int bits_to_add = bit_length(polynomial) - 1;
    message <<= bits_to_add;

    while (bit_length(message) >= bit_length(polynomial)) {
        message ^= polynomial << (bit_length(message) - bit_length(polynomial));
    }

    return message;
}

int main() {
    int message = 0b1010101010, polynomial = 0b11001;
    int rem = bit_length(polynomial) - 1;
    int remainder = crc(message, polynomial);

    int code = (message << (bit_length(polynomial) - 1)) | remainder;

    cout << "Original Message:       " << bitset<16>(message) << '\n'
         << "Generator Polynomial:   " << bitset<16>(polynomial) << '\n'
         << "CRC Bit Length:         " << rem << " bits\n"
         << "Message with Zeros:     " << bitset<16>(message << rem) << '\n'
         << "CRC Remainder:          " << bitset<16>(remainder) << '\n'
         << "Transmitted CRC Code:   " << bitset<16>(code) << '\n';

    int verify = crc(code, polynomial);
    cout << "Verification Remainder: " << bitset<16>(verify) << '\n';

    if (verify) {
        cout << "Verification Status:    FAILED\n"
             << "Result: An error was detected in the data.\n";
        return -1;
    }

    cout << "Verification Status:    PASSED\n"
         << "Result: No error was detected by the CRC check.\n";

    return 0;
}
