import unittest
from intake import admit

class Arrivals(unittest.TestCase):
    def test_midday(self):
        self.assertTrue(admit(('09:00', '16:30', True), '12:00'))
        self.assertFalse(admit(('09:00', '16:30', True), '16:30'))
