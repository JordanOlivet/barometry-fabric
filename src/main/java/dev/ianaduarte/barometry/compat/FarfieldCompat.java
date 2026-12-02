package dev.ianaduarte.barometry.compat;

import dev.ianaduarte.barometry.Barometry;
import io.lakio.farfield.api.client.FarfieldClientApi;
import io.lakio.farfield.api.client.LodFrame;
import net.minecraft.client.renderer.ShaderInstance;
import org.joml.Matrix4f;

/**
 * Farfield draws its distant terrain with a depth range of its own, so the game's depth buffer holds sky there
 * when the clouds are drawn. Its client API hands that terrain's depth over, and the cloud shader drops the
 * fragments that lie behind it. Only loaded when Farfield is.
 */
public final class FarfieldCompat {
	private static final float[] INVERSE = new float[16];
	private static final Matrix4f MATRIX = new Matrix4f();

	private FarfieldCompat() {}

	public static void init() {
		FarfieldClientApi.requestLodDepth(Barometry.MOD_ID);
	}

	public static void apply(ShaderInstance shader) {
		LodFrame lods = FarfieldClientApi.lodFrame();
		shader.safeGetUniform("LodActive").set(lods.active() ? 1f : 0f);
		if(!lods.active()) return;

		lods.inverseViewProjection(INVERSE);
		shader.safeGetUniform("LodInverse").set(MATRIX.set(INVERSE));
		shader.safeGetUniform("LodFlags").set(lods.reverseZ() ? 1f : 0f, lods.zeroToOne() ? 1f : 0f);
		shader.setSampler("LodDepth", lods.depthTexture());
	}
}
