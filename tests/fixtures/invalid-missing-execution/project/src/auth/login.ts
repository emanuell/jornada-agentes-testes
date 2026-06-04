export function login(email: string, password: string) {
  return { authenticated: email === "user@example.com" && password === "valid-password" };
}
