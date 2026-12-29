plugins {
    id("com.android.ai-pack")
}

aiPack {
    packName = "ai_model_b"
    dynamicDelivery {
        deliveryType = "on-demand"
    }
}
