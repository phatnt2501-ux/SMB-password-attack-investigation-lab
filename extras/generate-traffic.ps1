# Run on VM1 while Wireshark captures. Credentials are fake.
ipconfig /flushdns
ping -4 8.8.8.8
nslookup example.com 8.8.8.8
curl.exe -4 http://example.com
curl.exe -4 -I https://example.com
curl.exe -4 -d "username=test&password=FakePass123" http://httpbin.org/post
