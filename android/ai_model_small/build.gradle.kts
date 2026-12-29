plugins {
    id("com.android.ai-pack")
}

aiPack {
    packName = "ai_model_small"
    dynamicDelivery {
        deliveryType = "on-demand"
    }
}
