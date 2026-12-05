export function meController(_req, res) {
    const user = res.locals.user;
    res.status(200).json({
        success: true,
        message: "Authenticated user retrieved successfully",
        data: {
            user,
        },
    });
}
