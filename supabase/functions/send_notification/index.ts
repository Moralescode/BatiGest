import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

serve(async (req) => {
  try {
    const { message, fcmToken } = await req.json()

    if (!message || !fcmToken) {
      return new Response(
        JSON.stringify({ error: "message and fcmToken are required" }),
        { status: 400, headers: { "Content-Type": "application/json" } },
      )
    }

    // The FCM server key should be stored as a secret in Supabase
    const fcmServerKey = Deno.env.get("FCM_SERVER_KEY")

    if (!fcmServerKey) {
      return new Response(
        JSON.stringify({ error: "FCM_SERVER_KEY is not set" }),
        { status: 500, headers: { "Content-Type": "application/json" } },
      )
    }

    const notification = {
      to: fcmToken,
      notification: {
        title: "New Message",
        body: message,
        sound: "default",
      },
      priority: "high",
    };

    const response = await fetch("https://fcm.googleapis.com/fcm/send", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `key=${fcmServerKey}`,
      },
      body: JSON.stringify(notification),
    });

    if (!response.ok) {
      const errorData = await response.json();
      console.error("FCM send error:", errorData);
      return new Response(
        JSON.stringify({ error: "Failed to send notification", details: errorData }),
        { status: 500, headers: { "Content-Type": "application/json" } },
      )
    }

    return new Response(
      JSON.stringify({ success: true }),
      { headers: { "Content-Type": "application/json" } },
    )

  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } },
    )
  }
})