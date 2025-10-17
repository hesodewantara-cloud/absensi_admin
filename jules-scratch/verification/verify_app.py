import asyncio
from playwright.async_api import async_playwright, expect

async def main():
    async with async_playwright() as p:
        # Connect to the running Flutter application
        browser = await p.chromium.connect_over_cdp("http://localhost:9222")
        context = browser.contexts[0]
        page = context.pages[0]

        await page.screenshot(path="jules-scratch/verification/01_splash_screen.png")
        await asyncio.sleep(3)

        # Assuming the app navigates to the login screen
        await page.screenshot(path="jules-scratch/verification/02_login_screen.png")

        # Since we can't actually log in, we'll just navigate to the dashboard
        # This part of the script would need to be adjusted for a real app with login
        # For now, we assume the app is in a state where we can see the dashboard
        # by just waiting. In a real scenario, we would fill in the form and click login.

        # Let's assume we are on the dashboard after login
        await asyncio.sleep(5) # Wait for dashboard to load
        await page.screenshot(path="jules-scratch/verification/03_dashboard.png")

        # Navigate to Users
        await page.get_by_text("Users").click()
        await asyncio.sleep(1)
        await page.screenshot(path="jules-scratch/verification/04_users.png")

        # Navigate to Rooms
        await page.get_by_text("Rooms").click()
        await asyncio.sleep(1)
        await page.screenshot(path="jules-scratch/verification/05_rooms.png")

        # Navigate to Attendance
        await page.get_by_text("Attendance").click()
        await asyncio.sleep(1)
        await page.screenshot(path="jules-scratch/verification/06_attendance.png")

        # Navigate to Sick Leaves
        await page.get_by_text("Sick Leaves").click()
        await asyncio.sleep(1)
        await page.screenshot(path="jules-scratch/verification/07_sick_leaves.png")

        # Navigate to Settings
        await page.get_by_label("settings").click()
        await asyncio.sleep(1)
        await page.screenshot(path="jules-scratch/verification/08_settings.png")

        await browser.close()

if __name__ == "__main__":
    asyncio.run(main())