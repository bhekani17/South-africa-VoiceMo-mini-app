export async function enqueueTransactionEvent(queue, event) {
  await queue.send({ type: 'TRANSACTION_EVENT', payload: event });
}
