plugins {
    id("com.android.ai-pack")
}

aiPack {
    packName = "ai_model_a"
    dynamicDelivery {
        deliveryType = "on-demand"
    }
}
