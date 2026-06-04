export function login(email: string, password: string) {
  if (email === "user@example.com" && password === "valid-password") {
    return { authenticated: true };
  }

  return { authenticated: false };
}
