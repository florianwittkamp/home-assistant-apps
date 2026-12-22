// The tunnel launches a STDIO process. Keep each session on a private socket.
import { connect } from 'node:net';

const socket = connect(process.env.BRING_SOCKET);
socket.on('error', () => process.exit(1));
socket.on('close', () => process.stdin.unref?.());
process.stdin.pipe(socket).pipe(process.stdout);
